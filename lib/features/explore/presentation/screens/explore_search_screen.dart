import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/utils/loading_overlay.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_search_models.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_search_bloc.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_search_event.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_search_state.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_category_chips.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_section_widgets.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_search_filter_sheet.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_search_result_card.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_search_suggestions_overlay.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_search_toolbar.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_search_top_bar.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_state.dart';

/// Adaptive Phase 5 destination & filter Search screen (`ExploreSearchScreen`).
///
/// Slides up over the navigation shell with a Hero-shared destination field,
/// 400ms debounced `searchDestination` autocomplete / recent-searches overlay,
/// `getFilter` type chips & centered modal filter sheet, `getSortBy` dropdown,
/// and paginated single-column (Compact) or 2-column (Tablet/Desktop) cards.
class ExploreSearchScreen extends StatefulWidget {
  /// Creates an [ExploreSearchScreen] carrying optional initial [args].
  const ExploreSearchScreen({
    this.args,
    this.searchBloc,
    this.savedStaysCubit,
    super.key,
  });

  /// Initial destination, category, date range, and heading context from Explore.
  final ExploreSearchArgs? args;

  /// Optional BLoC override for widget tests.
  final ExploreSearchBloc? searchBloc;

  /// Optional SavedStaysCubit override for widget tests.
  final SavedStaysCubit? savedStaysCubit;

  @override
  State<ExploreSearchScreen> createState() => _ExploreSearchScreenState();
}

class _ExploreSearchScreenState extends State<ExploreSearchScreen> {
  late final ExploreSearchBloc? _searchBloc;
  late final bool _ownsBloc;
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final ScrollController _scrollController;
  bool _wasFetchingOverlay = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.args?.destination?.name ?? '',
    );
    _focusNode = FocusNode()..addListener(_handleFocusChange);
    _scrollController = ScrollController()..addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });

    final ExploreSearchBloc? provided = widget.searchBloc;
    if (provided != null) {
      _searchBloc = provided;
      _ownsBloc = false;
    } else if (Injection.getIt.isRegistered<ExploreSearchBloc>()) {
      _searchBloc = Injection.getIt<ExploreSearchBloc>()
        ..add(ExploreSearchStarted(widget.args));
      _ownsBloc = true;
    } else {
      _searchBloc = null;
      _ownsBloc = false;
    }
  }

  @override
  void dispose() {
    LoadingOverlay.hide();
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    if (_ownsBloc) {
      _searchBloc?.close();
    }
    super.dispose();
  }

  void _handleFocusChange() {
    _searchBloc?.add(ExploreSearchFocusChanged(_focusNode.hasFocus));
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final ScrollPosition pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      _searchBloc?.add(const ExploreSearchLoadMoreRequested());
    }
  }

  T? _tryReadBloc<T extends StateStreamableSource<Object?>>() {
    try {
      return BlocProvider.of<T>(context);
    } catch (_) {
      return null;
    }
  }

  Future<void> _openFilterSheet(
    BuildContext context,
    ExploreSearchState state,
  ) async {
    context.unfocusKeyboard();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExploreSearchFilterSheet(
        meta: state.filtersMeta,
        initialFilters: state.filters,
        initialArrivalDate: state.arrivalDate,
        initialDepartureDate: state.departureDate,
        onApply: (
          ExploreSearchFilters next,
          DateTime arrivalDate,
          DateTime departureDate,
        ) {
          _searchBloc?.add(
            ExploreSearchFiltersApplied(
              next,
              arrivalDate: arrivalDate,
              departureDate: departureDate,
            ),
          );
        },
        onReset: () {
          _searchBloc?.add(const ExploreSearchFiltersReset());
        },
      ),
    );
  }

  String _heroTagFor(String stayId) => 'stay_hero_search_$stayId';

  void _openListingDetail(BuildContext context, StayListing listing) {
    context.unfocusKeyboard();
    final ExploreSearchState? currentState = _searchBloc?.state;
    context.appNavigator.push<void>(
      AppRouteNames.listingDetail,
      pathParameters: <String, String>{'id': listing.id},
      payload: ListingDetailArgs(
        stayId: listing.id,
        listing: listing,
        arrivalDate: currentState?.arrivalDate,
        departureDate: currentState?.departureDate,
        adults: currentState?.filters.adults ?? 1,
        roomQty: currentState?.filters.roomQty ?? 1,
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
    final ExploreSearchBloc? bloc = _searchBloc;
    if (bloc == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final SavedStaysCubit? savedCubit =
        widget.savedStaysCubit ?? _tryReadBloc<SavedStaysCubit>();

    return BlocProvider<ExploreSearchBloc>.value(
      value: bloc,
      child: BlocListener<ExploreSearchBloc, ExploreSearchState>(
        listenWhen: (ExploreSearchState prev, ExploreSearchState curr) =>
            prev.query != curr.query ||
            prev.isFetchingOverlay != curr.isFetchingOverlay ||
            (prev.status != curr.status &&
                curr.status == ExploreSectionStatus.failure &&
                curr.errorKey == ExploreErrorKey.rateLimited) ||
            (prev.loadMoreErrorKey != curr.loadMoreErrorKey &&
                curr.loadMoreErrorKey == ExploreErrorKey.rateLimited),
        listener: (BuildContext listenerContext, ExploreSearchState state) {
          final AppLocalizations l10n = AppLocalization.of(listenerContext);
          if (_controller.text != state.query && !_focusNode.hasFocus) {
            _controller.value = TextEditingValue(
              text: state.query,
              selection: TextSelection.collapsed(offset: state.query.length),
            );
          }
          if (state.isFetchingOverlay != _wasFetchingOverlay) {
            _wasFetchingOverlay = state.isFetchingOverlay;
            if (state.isFetchingOverlay) {
              listenerContext.showLoading(message: l10n.exploreFetchingStays);
            } else {
              listenerContext.hideLoading();
            }
          }
          final bool isPageOneRateLimited =
              state.status == ExploreSectionStatus.failure &&
                  state.errorKey == ExploreErrorKey.rateLimited;
          final bool isLoadMoreRateLimited =
              state.loadMoreErrorKey == ExploreErrorKey.rateLimited;
          if (isPageOneRateLimited || isLoadMoreRateLimited) {
            final int? retrySeconds = state.rateLimitRetryAfterSeconds;
            final String message = (retrySeconds != null && retrySeconds > 0)
                ? l10n.exploreErrorRateLimitedWithRetry(retrySeconds)
                : l10n.exploreErrorRateLimited;
            listenerContext.showWarning(
              message,
              actionLabel: l10n.exploreRetry,
              onAction: () => bloc.add(
                isLoadMoreRateLimited
                    ? const ExploreSearchLoadMoreRetried()
                    : const ExploreSearchRetried(),
              ),
            );
          }
        },
        // Keep the results viewport full-height when the keyboard dismisses on
        // submit so Android's async IME close never exposes a blank bottom gap.
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.searchMaxContentWidth,
                ),
                child: Column(
                  children: <Widget>[
                    // Top Bar: destination field.
                    ExploreSearchTopBar(
                      controller: _controller,
                      focusNode: _focusNode,
                      onBackTap: () {
                        context.unfocusKeyboard();
                        Navigator.of(context).maybePop();
                      },
                      onQueryChanged: (String text) =>
                          bloc.add(ExploreSearchQueryChanged(text)),
                      onSubmitted: (String text) {
                        context.unfocusKeyboard();
                        bloc.add(ExploreSearchSubmitted(text));
                      },
                      onClearTap: () {
                        _controller.clear();
                        bloc.add(const ExploreSearchCleared());
                        _focusNode.requestFocus();
                      },
                    ),
                    // Main body (category chips + toolbar + results) + floating overlay.
                    Expanded(
                      child: Stack(
                        children: <Widget>[
                          GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () => context.unfocusKeyboard(),
                            child: Column(
                              children: <Widget>[
                                BlocSelector<
                                    ExploreSearchBloc,
                                    ExploreSearchState,
                                    (
                                      List<ExploreFilterCategory>,
                                      StayCategory,
                                    )>(
                                  bloc: bloc,
                                  selector: (ExploreSearchState s) =>
                                      (s.categories, s.selectedCategory),
                                  builder: (
                                    BuildContext context,
                                    (
                                      List<ExploreFilterCategory>,
                                      StayCategory,
                                    ) data,
                                  ) =>
                                      ExploreCategoryChips(
                                    categories: data.$1,
                                    selectedCategory: data.$2,
                                    onCategorySelected:
                                        (StayCategory category) {
                                      context.unfocusKeyboard();
                                      bloc.add(
                                        ExploreSearchCategoryChanged(category),
                                      );
                                    },
                                  ),
                                ),
                                BlocSelector<
                                    ExploreSearchBloc,
                                    ExploreSearchState,
                                    (
                                      int,
                                      int,
                                      List<ExploreSortOption>,
                                      ExploreSortOption?,
                                      ExploreSectionStatus,
                                    )>(
                                  bloc: bloc,
                                  selector: (ExploreSearchState s) => (
                                    s.totalCount,
                                    s.filters.activeFilterCount,
                                    s.sortOptions,
                                    s.selectedSort,
                                    s.status,
                                  ),
                                  builder: (
                                    BuildContext context,
                                    (
                                      int,
                                      int,
                                      List<ExploreSortOption>,
                                      ExploreSortOption?,
                                      ExploreSectionStatus,
                                    ) data,
                                  ) =>
                                      ExploreSearchToolbar(
                                    totalCount: data.$1,
                                    activeFilterCount: data.$2,
                                    sortOptions: data.$3,
                                    selectedSort: data.$4,
                                    status: data.$5,
                                    onFilterTap: () =>
                                        _openFilterSheet(context, bloc.state),
                                    onSortChanged: (ExploreSortOption? opt) {
                                      context.unfocusKeyboard();
                                      bloc.add(ExploreSearchSortChanged(opt));
                                    },
                                  ),
                                ),
                                Expanded(
                                  child: _SearchResultsBody(
                                    bloc: bloc,
                                    savedCubit: savedCubit,
                                    scrollController: _scrollController,
                                    onStayTap: (StayListing stay) =>
                                        _openListingDetail(context, stay),
                                    onToggleSave: (StayListing stay) =>
                                        _toggleSaved(context, savedCubit, stay),
                                    onChooseAnotherDestination: () {
                                      _controller.selection = TextSelection(
                                        baseOffset: 0,
                                        extentOffset: _controller.text.length,
                                      );
                                      _focusNode.requestFocus();
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Floating recent searches overlay.
                          BlocSelector<ExploreSearchBloc, ExploreSearchState,
                              (bool, List<DestinationItem>)>(
                            bloc: bloc,
                            selector: (ExploreSearchState s) => (
                              s.showSuggestionsOverlay,
                              s.recentSearches,
                            ),
                            builder: (
                              BuildContext context,
                              (bool, List<DestinationItem>) data,
                            ) {
                              if (!data.$1) return const SizedBox.shrink();
                              final double keyboardInset =
                                  MediaQuery.viewInsetsOf(context).bottom;
                              final double availableOverlayHeight =
                                  (context.screenHeight -
                                          context.viewPadding.top -
                                          keyboardInset -
                                          150)
                                      .clamp(
                                120.0,
                                context.isShortViewport ? 180.0 : 260.0,
                              );
                              return Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                child: ExploreSearchSuggestionsOverlay(
                                  isTypingNewQuery: false,
                                  isLoading: false,
                                  items: data.$2,
                                  maxHeight: availableOverlayHeight,
                                  onSelect: (DestinationItem destination) {
                                    _controller.value = TextEditingValue(
                                      text: destination.name,
                                      selection: TextSelection.collapsed(
                                        offset: destination.name.length,
                                      ),
                                    );
                                    context.unfocusKeyboard();
                                    bloc.add(
                                      ExploreSearchDestinationSelected(
                                        destination,
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchResultsBody extends StatelessWidget {
  const _SearchResultsBody({
    required this.bloc,
    required this.savedCubit,
    required this.scrollController,
    required this.onStayTap,
    required this.onToggleSave,
    required this.onChooseAnotherDestination,
  });

  final ExploreSearchBloc bloc;
  final SavedStaysCubit? savedCubit;
  final ScrollController scrollController;
  final ValueChanged<StayListing> onStayTap;
  final ValueChanged<StayListing> onToggleSave;
  final VoidCallback onChooseAnotherDestination;

  String _formatFilterPrice(
    BuildContext context,
    double amount,
    String currencyCode,
  ) {
    final String locale = Localizations.localeOf(context).languageCode;
    try {
      return NumberFormat.simpleCurrency(
        locale: currencyCode == 'INR' ? '${locale}_IN' : locale,
        name: currencyCode,
        decimalDigits: 0,
      ).format(amount.round());
    } catch (_) {
      return '$currencyCode ${amount.round()}';
    }
  }

  ({String headline, String actionLabel, VoidCallback onAction, IconData icon})
      _resolveEmptyCause(BuildContext context, ExploreSearchState state) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final String city = state.activeDestination?.name ??
        (state.query.trim().isNotEmpty ? state.query.trim() : 'Mumbai');
    final ExploreSearchFilters filters = state.filters;

    // 1. Price, room, or adult filters removed all stays.
    if (filters.hasActiveFilters) {
      final double? maxPrice = filters.maxPrice;
      final bool hasPriceFilter =
          filters.minPrice != null || filters.maxPrice != null;

      final String headline = maxPrice != null
          ? l10n.searchEmptyPriceOnly(
              _formatFilterPrice(
                context,
                maxPrice,
                state.filtersMeta.currencyCode,
              ),
            )
          : l10n.searchEmptyFiltered;

      return (
        headline: headline,
        actionLabel: l10n.searchResetFiltersAction,
        onAction: () => bloc.add(
              ExploreSearchFiltersApplied(
                hasPriceFilter
                    ? ExploreSearchFilters(
                        roomQty: filters.roomQty,
                        adults: filters.adults,
                      )
                    : const ExploreSearchFilters(),
              ),
            ),
        icon: Icons.filter_alt_off_rounded,
      );
    }

    // 2. Category chip has no stays in this destination.
    if (state.selectedCategory != StayCategory.all) {
      final String categoryLabel = AppLocalization.resolveStayCategory(
        l10n,
        state.selectedCategory,
      );
      return (
        headline: l10n.searchEmptyCategory(categoryLabel, city),
        actionLabel: l10n.searchShowAllCategories,
        onAction: () =>
            bloc.add(const ExploreSearchCategoryChanged(StayCategory.all)),
        icon: Icons.category_outlined,
      );
    }

    // 3. Destination itself has no stays — never show Reset, offer destination change.
    return (
      headline: l10n.searchEmptyDestination(city),
      actionLabel: l10n.searchChooseAnotherDestination,
      onAction: onChooseAnotherDestination,
      icon: Icons.travel_explore_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    // Adaptive layout switch: Compact (phone or short height <= 550) uses
    // single column; Medium/Expanded/Large/XL use 2-column grid.
    final bool useTwoColumns = !context.isCompactLayout;

    return BlocBuilder<ExploreSearchBloc, ExploreSearchState>(
      bloc: bloc,
      buildWhen: (ExploreSearchState prev, ExploreSearchState curr) =>
          prev.status != curr.status ||
          prev.results != curr.results ||
          prev.isLoadingMore != curr.isLoadingMore ||
          prev.hasMore != curr.hasMore ||
          prev.errorKey != curr.errorKey ||
          prev.selectedCategory != curr.selectedCategory ||
          prev.filters != curr.filters,
      builder: (BuildContext context, ExploreSearchState state) {
        if (state.status == ExploreSectionStatus.initial ||
            state.status == ExploreSectionStatus.loading) {
          return _SearchResultsShimmer(useTwoColumns: useTwoColumns);
        }

        if (state.status == ExploreSectionStatus.failure) {
          return ExploreFullScreenErrorView(
            errorKey: state.errorKey ?? ExploreErrorKey.unknown,
            retryAfterSeconds: state.rateLimitRetryAfterSeconds,
            onRetry: () => bloc.add(const ExploreSearchRetried()),
            secondaryLabel: l10n.searchChooseAnotherDestination,
            onSecondaryTap: onChooseAnotherDestination,
          );
        }

        if (state.results.isEmpty) {
          final ({
            String headline,
            String actionLabel,
            VoidCallback onAction,
            IconData icon,
          }) empty = _resolveEmptyCause(context, state);
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.pagePadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ExploreSectionEmptyTile(
                    message: empty.headline,
                    icon: empty.icon,
                  ),
                  const SizedBox(height: AppConstants.sectionSpacing),
                  context.themedOutlinedButton(
                    label: empty.actionLabel,
                    onPressed: empty.onAction,
                  ),
                ],
              ),
            ),
          );
        }

        Widget buildGridOrList(SavedStaysState? savedState) {
          bool isSaved(String id) => savedState?.isSaved(id) ?? false;

          return CustomScrollView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              if (useTwoColumns)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.sectionSpacing,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: AppConstants.sectionSpacing,
                      mainAxisSpacing: AppConstants.sectionSpacing,
                      mainAxisExtent: 152.0 *
                          MediaQuery.textScalerOf(context)
                              .scale(1.0)
                              .clamp(1.0, 1.35),
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int index) {
                        final StayListing stay = state.results[index];
                        return ExploreSearchResultCard(
                          listing: stay,
                          heroTag: 'stay_hero_search_${stay.id}',
                          isSaved: isSaved(stay.id),
                          onTap: () => onStayTap(stay),
                          onToggleSave: () => onToggleSave(stay),
                        );
                      },
                      childCount: state.results.length,
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.sectionSpacing,
                  ),
                  sliver: SliverList.separated(
                    itemCount: state.results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) {
                      final StayListing stay = state.results[index];
                      return ExploreSearchResultCard(
                        listing: stay,
                        heroTag: 'stay_hero_search_${stay.id}',
                        isSaved: isSaved(stay.id),
                        onTap: () => onStayTap(stay),
                        onToggleSave: () => onToggleSave(stay),
                      );
                    },
                  ),
                ),
              // Pagination footer: spinner while loading more, error+retry on failure,
              // or end message when all pages are loaded.
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppConstants.sectionSpacing,
                    AppConstants.pagePadding,
                    AppConstants.sectionSpacing,
                    AppConstants.pagePadding +
                        MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: Center(
                    child: state.isLoadingMore
                        ? const CircularProgressIndicator()
                        : state.loadMoreErrorKey != null
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    state.loadMoreErrorKey ==
                                                ExploreErrorKey.rateLimited &&
                                            (state.rateLimitRetryAfterSeconds ??
                                                    0) >
                                                0
                                        ? l10n.exploreErrorRateLimitedWithRetry(
                                            state.rateLimitRetryAfterSeconds!,
                                          )
                                        : AppLocalization.resolveExploreError(
                                            l10n,
                                            state.loadMoreErrorKey!,
                                          ),
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  context.themedTextButton(
                                    onPressed: () => bloc.add(
                                      const ExploreSearchLoadMoreRetried(),
                                    ),
                                    child: Text(l10n.exploreRetry),
                                  ),
                                ],
                              )
                            : (!state.hasMore
                                ? Text(
                                    l10n.searchEndOfResults,
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  )
                                : const SizedBox.shrink()),
                  ),
                ),
              ),
            ],
          );
        }

        final SavedStaysCubit? activeSavedCubit = savedCubit;
        if (activeSavedCubit == null) {
          return buildGridOrList(null);
        }
        return BlocBuilder<SavedStaysCubit, SavedStaysState>(
          bloc: activeSavedCubit,
          builder: (BuildContext context, SavedStaysState savedState) =>
              buildGridOrList(savedState),
        );
      },
    );
  }
}

/// Animated 5-item shimmer skeleton matching `ExploreSearchResultCard`
/// geometry in both Compact list and Tablet 2-column grid layouts.
class _SearchResultsShimmer extends StatefulWidget {
  const _SearchResultsShimmer({required this.useTwoColumns});

  final bool useTwoColumns;

  @override
  State<_SearchResultsShimmer> createState() => _SearchResultsShimmerState();
}

class _SearchResultsShimmerState extends State<_SearchResultsShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final ColorScheme scheme = context.colorScheme;
    final double scale =
        MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.35);

    Widget buildCard(double opacity) {
      final Color base = scheme.surfaceContainerHighest.withValues(
        alpha: reduceMotion ? 0.55 : opacity,
      );
      return Container(
        height: 132,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          border: Border.all(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: <Widget>[
            Container(
              width: AppConstants.searchResultImageWidth,
              color: base,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    Container(
                      height: 14,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: base,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    Container(
                      height: 12,
                      width: 130,
                      decoration: BoxDecoration(
                        color: base,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    Container(
                      height: 14,
                      width: 96,
                      decoration: BoxDecoration(
                        color: base,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? _) {
        final double opacity = 0.35 + (_controller.value * 0.40);
        if (widget.useTwoColumns) {
          return GridView.builder(
            padding: const EdgeInsets.all(AppConstants.sectionSpacing),
            itemCount: AppConstants.exploreSectionPreviewLimit,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppConstants.sectionSpacing,
              mainAxisSpacing: AppConstants.sectionSpacing,
              mainAxisExtent: 152.0 * scale,
            ),
            itemBuilder: (_, __) => buildCard(opacity),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppConstants.sectionSpacing),
          itemCount: AppConstants.exploreSectionPreviewLimit,
          separatorBuilder: (_, __) =>
              const SizedBox(height: AppConstants.sectionSpacing),
          itemBuilder: (_, __) => buildCard(opacity),
        );
      },
    );
  }
}
