import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_bloc.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_event.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_state.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_destinations_carousel.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_section_widgets.dart';

/// Dedicated popular-destinations grid screen opened from the
/// `"Popular destinations"` `"See all"` button (`/explore/destinations`).
///
/// Renders destination cards in a 2-column grid on phones and 3-column grid on
/// tablets. Tapping any destination opens `ExploreSearchScreen` prefilled and
/// immediately searched for that destination while preserving its `✕` clear rule.
class ExploreDestinationsScreen extends StatefulWidget {
  /// Creates an [ExploreDestinationsScreen].
  const ExploreDestinationsScreen({
    this.args,
    this.exploreBloc,
    super.key,
  });

  /// Optional route payload carrying the live [ExploreBloc] reference.
  final ExploreRouteBlocArgs? args;

  /// Optional BLoC override for isolated widget tests.
  final ExploreBloc? exploreBloc;

  @override
  State<ExploreDestinationsScreen> createState() =>
      _ExploreDestinationsScreenState();
}

class _ExploreDestinationsScreenState extends State<ExploreDestinationsScreen> {
  late final ExploreBloc? _exploreBloc;
  late final bool _ownsBloc;

  @override
  void initState() {
    super.initState();
    final ExploreBloc? candidate = widget.exploreBloc ??
        (widget.args?.exploreBloc is ExploreBloc &&
                !(widget.args!.exploreBloc! as ExploreBloc).isClosed
            ? widget.args!.exploreBloc! as ExploreBloc
            : null) ??
        _tryReadBloc<ExploreBloc>();

    if (candidate != null) {
      _exploreBloc = candidate;
      _ownsBloc = false;
      final ExploreSectionData<DestinationItem> current =
          candidate.state.destinations;
      if (current.status == ExploreSectionStatus.initial ||
          current.status == ExploreSectionStatus.failure) {
        candidate.add(
          const ExploreSectionEnsureLoaded(ExploreSectionKind.destinations),
        );
      }
    } else if (Injection.getIt.isRegistered<ExploreBloc>()) {
      _exploreBloc = Injection.getIt<ExploreBloc>()
        ..add(
          const ExploreSectionEnsureLoaded(ExploreSectionKind.destinations),
        );
      _ownsBloc = true;
    } else {
      _exploreBloc = null;
      _ownsBloc = false;
    }
  }

  @override
  void dispose() {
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

  void _openDestinationSearch(
    BuildContext context,
    ExploreState state,
    DestinationItem destination,
  ) {
    context.appNavigator.push<void>(
      AppRouteNames.exploreSearch,
      payload: ExploreSearchArgs(
        destination: destination,
        category: state.selectedCategory,
        arrivalDate: state.arrivalDate,
        departureDate: state.departureDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ExploreBloc? bloc = _exploreBloc;
    if (bloc == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final AppLocalizations l10n = AppLocalization.of(context);
    final int columns = context.isCompactLayout ? 2 : 3;
    final double scale =
        MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.45);

    return BlocProvider<ExploreBloc>.value(
      value: bloc,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: BlocSelector<ExploreBloc, ExploreState,
              ExploreSectionData<DestinationItem>>(
            bloc: bloc,
            selector: (ExploreState s) => s.destinations,
            builder: (
              BuildContext context,
              ExploreSectionData<DestinationItem> destinations,
            ) {
              final bool showCount =
                  destinations.status == ExploreSectionStatus.loaded &&
                      destinations.items.isNotEmpty;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.exploreSectionDestinations,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (showCount)
                    Text(
                      l10n.exploreDestinationsSummaryCount(
                        destinations.items.length,
                      ),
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
              constraints: const BoxConstraints(
                maxWidth: AppConstants.searchMaxContentWidth,
              ),
              child: BlocBuilder<ExploreBloc, ExploreState>(
                bloc: bloc,
                buildWhen: (ExploreState prev, ExploreState curr) =>
                    prev.destinations != curr.destinations ||
                    prev.activeDestination != curr.activeDestination,
                builder: (BuildContext context, ExploreState state) {
                  return _buildBody(
                    context,
                    l10n,
                    bloc,
                    state,
                    columns,
                    scale,
                  );
                },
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
    ExploreState state,
    int columns,
    double scale,
  ) {
    final ExploreSectionData<DestinationItem> section = state.destinations;
    final ColorScheme scheme = context.colorScheme;

    switch (section.status) {
      case ExploreSectionStatus.initial:
      case ExploreSectionStatus.loading:
        return GridView.builder(
          padding: const EdgeInsets.all(AppConstants.sectionSpacing),
          itemCount: columns * 2,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 194.0 * scale,
          ),
          itemBuilder: (_, __) => Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppConstants.cardRadius),
              border: Border.all(color: scheme.outlineVariant),
            ),
          ),
        );

      case ExploreSectionStatus.failure:
        return ExploreFullScreenErrorView(
          errorKey: section.errorKey ?? ExploreErrorKey.unknown,
          retryAfterSeconds: state.rateLimitRetryAfterSeconds,
          onRetry: () => bloc.add(
            const ExploreSectionRetried(ExploreSectionKind.destinations),
          ),
        );

      case ExploreSectionStatus.loaded:
        if (section.items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.sectionSpacing),
              child: ExploreSectionEmptyTile(
                message: l10n.exploreEmptyDestinations,
                icon: Icons.travel_explore_rounded,
              ),
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(AppConstants.sectionSpacing),
          itemCount: section.items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 194.0 * scale,
          ),
          itemBuilder: (BuildContext context, int index) {
            final DestinationItem item = section.items[index];
            return ExploreDestinationCard(
              item: item,
              isSelected: state.activeDestination?.destId == item.destId,
              onTap: () => _openDestinationSearch(context, state, item),
            );
          },
        );
    }
  }
}
