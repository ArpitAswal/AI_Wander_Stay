import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_bloc.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_event.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_state.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_section_widgets.dart';
import 'package:wanderstay/features/explore/presentation/widgets/stay_listing_card.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_state.dart';

/// Dedicated single-column stays list screen opened from a stay section's
/// `"See all"` button (`/explore/section/:key`, e.g. `featured`, `topRated`,
/// `categoryStays`).
///
/// Reads items directly from [ExploreBloc] with zero extra API calls when
/// already loaded, loads the section once on cold starts/deep links, and
/// paginates only when `hasMore` is `true` while honoring quota guards.
class ExploreSectionScreen extends StatefulWidget {
  /// Creates an [ExploreSectionScreen] for [sectionKey].
  const ExploreSectionScreen({
    required this.sectionKey,
    this.args,
    this.exploreBloc,
    this.savedStaysCubit,
    super.key,
  });

  /// Route parameter `:key` (`featured`, `topRated`, or `categoryStays`).
  final String sectionKey;

  /// Optional route payload carrying the live [ExploreBloc] reference.
  final ExploreRouteBlocArgs? args;

  /// Optional BLoC override for isolated widget tests.
  final ExploreBloc? exploreBloc;

  /// Optional saved-stays cubit override for isolated widget tests.
  final SavedStaysCubit? savedStaysCubit;

  @override
  State<ExploreSectionScreen> createState() => _ExploreSectionScreenState();
}

class _ExploreSectionScreenState extends State<ExploreSectionScreen> {
  static const double _maxSingleColumnWidth = 680.0;

  late final ExploreSectionKind _sectionKind;
  late final ExploreBloc? _exploreBloc;
  late final bool _ownsBloc;
  late final ScrollController _scrollController;
  ExploreErrorKey? _lastLoadMoreError;

  @override
  void initState() {
    super.initState();
    _sectionKind = ExploreSectionKind.fromStayRouteKey(widget.sectionKey);
    _scrollController = ScrollController()..addListener(_handleScroll);

    final ExploreBloc? candidate = widget.exploreBloc ??
        (widget.args?.exploreBloc is ExploreBloc &&
                !(widget.args!.exploreBloc! as ExploreBloc).isClosed
            ? widget.args!.exploreBloc! as ExploreBloc
            : null) ??
        _tryReadBloc<ExploreBloc>();

    if (candidate != null) {
      _exploreBloc = candidate;
      _ownsBloc = false;
      final ExploreSectionData<StayListing> current =
          candidate.state.staySectionFor(_sectionKind);
      if (current.status == ExploreSectionStatus.initial ||
          current.status == ExploreSectionStatus.failure) {
        candidate.add(ExploreSectionEnsureLoaded(_sectionKind));
      }
    } else if (Injection.getIt.isRegistered<ExploreBloc>()) {
      _exploreBloc = Injection.getIt<ExploreBloc>()
        ..add(ExploreSectionEnsureLoaded(_sectionKind));
      _ownsBloc = true;
    } else {
      _exploreBloc = null;
      _ownsBloc = false;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    if (_ownsBloc) {
      _exploreBloc?.close();
    }
    super.dispose();
  }

  T? _tryReadBloc<T extends StateStreamableSource<Object?>>() {
    try {
      return BlocProvider.of<T>(context);
    } catch (_) {
      return null;
    }
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final ExploreBloc? bloc = _exploreBloc;
    if (bloc == null) return;
    final ExploreSectionData<StayListing> section =
        bloc.state.staySectionFor(_sectionKind);
    if (!section.hasMore ||
        section.isLoadingMore ||
        section.loadMoreErrorKey != null) {
      return;
    }
    final ScrollPosition pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      bloc.add(ExploreSectionLoadMoreRequested(_sectionKind));
    }
  }

  String _resolveSectionTitle(AppLocalizations l10n, ExploreState state) {
    final String activeCity = state.activeDestination?.name ??
        state.resolvedLocation?.city ??
        ApiConfig.defaultCity;
    return switch (_sectionKind) {
      ExploreSectionKind.detailPreview => l10n.exploreSectionDetailPreview,
      ExploreSectionKind.featured => l10n.exploreSectionFeatured(activeCity),
      ExploreSectionKind.topRated => l10n.exploreSectionTopRated,
      ExploreSectionKind.categoryStays ||
      ExploreSectionKind.destinations =>
        state.selectedCategory == StayCategory.all
            ? l10n.exploreSectionAllStays(activeCity)
            : l10n.exploreSectionCategory(
                AppLocalization.resolveStayCategory(
                  l10n,
                  state.selectedCategory,
                ),
                activeCity,
              ),
    };
  }

  String _heroTagFor(String stayId) =>
      'stay_hero_section_${_sectionKind.routeKey}_$stayId';

  void _openListingDetail(BuildContext context, StayListing listing) {
    final ExploreState? currentState = _exploreBloc?.state;
    context.appNavigator.push<void>(
      AppRouteNames.listingDetail,
      pathParameters: <String, String>{'id': listing.id},
      payload: ListingDetailArgs(
        stayId: listing.id,
        listing: listing,
        arrivalDate: currentState?.arrivalDate,
        departureDate: currentState?.departureDate,
        heroTag: _heroTagFor(listing.id),
      ),
    );
  }

  Future<void> _toggleSaved(
    BuildContext context,
    SavedStaysCubit? cubit,
    StayListing listing,
  ) async {
    if (cubit == null) return;
    final AppLocalizations l10n = AppLocalization.of(context);
    final bool saved = await cubit.toggleSaved(listing);
    if (!context.mounted) return;
    MessageUtils.showSuccessToast(
      context,
      saved ? l10n.exploreSaveToggleAdded : l10n.exploreSaveToggleRemoved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ExploreBloc? bloc = _exploreBloc;
    if (bloc == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final AppLocalizations l10n = AppLocalization.of(context);
    final SavedStaysCubit? savedCubit =
        widget.savedStaysCubit ?? _tryReadBloc<SavedStaysCubit>();

    return BlocProvider<ExploreBloc>.value(
      value: bloc,
      child: BlocListener<ExploreBloc, ExploreState>(
        bloc: bloc,
        listenWhen: (ExploreState prev, ExploreState curr) {
          final ExploreSectionData<StayListing> prevSec =
              prev.staySectionFor(_sectionKind);
          final ExploreSectionData<StayListing> currSec =
              curr.staySectionFor(_sectionKind);
          return prevSec.loadMoreErrorKey != currSec.loadMoreErrorKey ||
              prevSec.errorKey != currSec.errorKey;
        },
        listener: (BuildContext listenerContext, ExploreState state) {
          final ExploreSectionData<StayListing> sec =
              state.staySectionFor(_sectionKind);
          final ExploreErrorKey? rateErr =
              sec.loadMoreErrorKey == ExploreErrorKey.rateLimited
                  ? sec.loadMoreErrorKey
                  : (sec.errorKey == ExploreErrorKey.rateLimited
                      ? sec.errorKey
                      : null);
          if (rateErr != null && _lastLoadMoreError != rateErr) {
            _lastLoadMoreError = rateErr;
            final int? retrySeconds = state.rateLimitRetryAfterSeconds;
            final String message = (retrySeconds != null && retrySeconds > 0)
                ? l10n.exploreErrorRateLimitedWithRetry(retrySeconds)
                : l10n.exploreErrorRateLimited;
            listenerContext.showWarning(
              message,
              actionLabel: l10n.exploreRetry,
              onAction: () => bloc.add(
                sec.loadMoreErrorKey != null
                    ? ExploreSectionLoadMoreRetried(_sectionKind)
                    : ExploreSectionEnsureLoaded(_sectionKind),
              ),
            );
          } else if (rateErr == null) {
            _lastLoadMoreError = null;
          }
        },
        child: Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: BlocBuilder<ExploreBloc, ExploreState>(
              bloc: bloc,
              buildWhen: (ExploreState prev, ExploreState curr) =>
                  prev.activeDestination != curr.activeDestination ||
                  prev.resolvedLocation != curr.resolvedLocation ||
                  prev.selectedCategory != curr.selectedCategory ||
                  prev.staySectionFor(_sectionKind) !=
                      curr.staySectionFor(_sectionKind),
              builder: (BuildContext context, ExploreState state) {
                final ExploreSectionData<StayListing> section =
                    state.staySectionFor(_sectionKind);
                final String title = _resolveSectionTitle(l10n, state);
                final int count = section.effectiveTotalCount;
                final bool showCount =
                    section.status == ExploreSectionStatus.loaded && count > 0;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (showCount)
                      Text(
                        l10n.exploreSectionStaysCount(count),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          body: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: _maxSingleColumnWidth),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final double availableCardWidth = (constraints.maxWidth -
                            (AppConstants.sectionSpacing * 2))
                        .clamp(200.0, _maxSingleColumnWidth);
                    final double photoHeight =
                        StayListingCard.adaptiveSectionPhotoHeight(
                      context,
                      availableWidth: availableCardWidth,
                    );
                    return BlocBuilder<ExploreBloc, ExploreState>(
                      bloc: bloc,
                      buildWhen: (ExploreState prev, ExploreState curr) =>
                          prev.staySectionFor(_sectionKind) !=
                          curr.staySectionFor(_sectionKind),
                      builder: (BuildContext context, ExploreState state) {
                        final ExploreSectionData<StayListing> section =
                            state.staySectionFor(_sectionKind);
                        return _buildBody(
                          context,
                          l10n,
                          bloc,
                          section,
                          savedCubit,
                          photoHeight: photoHeight,
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    ExploreBloc bloc,
    ExploreSectionData<StayListing> section,
    SavedStaysCubit? savedCubit, {
    required double photoHeight,
  }) {
    final ColorScheme scheme = context.colorScheme;
    final double cardHeight = StayListingCard.calculateCardHeight(
      context,
      photoHeight: photoHeight,
    );

    switch (section.status) {
      case ExploreSectionStatus.initial:
      case ExploreSectionStatus.loading:
        return ListView.separated(
          padding: const EdgeInsets.all(AppConstants.sectionSpacing),
          itemCount: 4,
          separatorBuilder: (_, __) =>
              const SizedBox(height: AppConstants.sectionSpacing),
          itemBuilder: (_, __) => SizedBox(
            height: cardHeight,
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                border: Border.all(color: scheme.outlineVariant),
              ),
            ),
          ),
        );

      case ExploreSectionStatus.failure:
        return ExploreFullScreenErrorView(
          errorKey: section.errorKey ?? ExploreErrorKey.unknown,
          retryAfterSeconds: bloc.state.rateLimitRetryAfterSeconds,
          onRetry: () => bloc.add(ExploreSectionRetried(_sectionKind)),
        );

      case ExploreSectionStatus.loaded:
        if (section.items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.sectionSpacing),
              child: ExploreSectionEmptyTile(message: l10n.exploreEmptySection),
            ),
          );
        }

        final bool hasFooter = section.isLoadingMore ||
            section.loadMoreErrorKey != null ||
            (!section.hasMore && section.items.isNotEmpty);

        return _wrapSavedState(
          savedCubit,
          (SavedStaysState? savedState) {
            bool isSaved(String id) => savedState?.isSaved(id) ?? false;
            return ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.all(AppConstants.sectionSpacing),
              itemCount: section.items.length + (hasFooter ? 1 : 0),
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppConstants.sectionSpacing),
              itemBuilder: (BuildContext context, int index) {
                if (index >= section.items.length) {
                  return _buildFooter(context, l10n, bloc, section);
                }
                final StayListing stay = section.items[index];
                return SizedBox(
                  height: cardHeight,
                  child: StayListingCard(
                    listing: stay,
                    photoHeight: photoHeight,
                    heroTag: _heroTagFor(stay.id),
                    isSaved: isSaved(stay.id),
                    onTap: () => _openListingDetail(context, stay),
                    onToggleSave: () => _toggleSaved(context, savedCubit, stay),
                  ),
                );
              },
            );
          },
        );
    }
  }

  Widget _buildFooter(
    BuildContext context,
    AppLocalizations l10n,
    ExploreBloc bloc,
    ExploreSectionData<StayListing> section,
  ) {
    if (section.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppConstants.sectionSpacing),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (section.loadMoreErrorKey != null) {
      return ExploreSectionRetryTile(
        message: AppLocalization.resolveExploreError(
          l10n,
          section.loadMoreErrorKey!,
        ),
        onRetry: () => bloc.add(ExploreSectionLoadMoreRetried(_sectionKind)),
      );
    }
    return Padding(
      padding:
          const EdgeInsets.symmetric(vertical: AppConstants.sectionSpacing),
      child: Center(
        child: Text(
          l10n.searchEndOfResults,
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _wrapSavedState(
    SavedStaysCubit? savedCubit,
    Widget Function(SavedStaysState? savedState) builder,
  ) {
    if (savedCubit == null) {
      return builder(null);
    }
    return BlocBuilder<SavedStaysCubit, SavedStaysState>(
      bloc: savedCubit,
      builder: (_, SavedStaysState savedState) => builder(savedState),
    );
  }
}
