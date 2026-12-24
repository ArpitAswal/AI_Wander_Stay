import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/services/location_service.dart';
import 'package:wanderstay/core/utils/loading_overlay.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_state.dart';
import 'package:wanderstay/features/cart/presentation/widgets/cart_icon_badge.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_bloc.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_event.dart';
import 'package:wanderstay/features/explore/presentation/bloc/explore_state.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_category_chips.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_destinations_carousel.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_guest_card.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_header.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_section_widgets.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';

/// Adaptive Booking.com-backed Explore discovery tab hosted inside `AppShell`.
///
/// Orchestrates OS location permission fallback (`India` / `Mumbai`), M3
/// date-range picking, RapidAPI JSON cache provenance (`"Showing saved results"`),
/// independent section retries, horizontal carousels on phones, responsive
/// 2/3-column Featured grids on tablets, app-wide heart bookmarks, and guest
/// sign-in encouragement without blocking guest browsing.
class ExploreScreen extends StatefulWidget {
  /// Creates the [ExploreScreen].
  ///
  /// Optional [exploreBloc], [savedStaysCubit], and [sessionCubit] overrides allow
  /// isolated widget testing without relying on global `get_it` registrations.
  const ExploreScreen({
    this.exploreBloc,
    this.savedStaysCubit,
    this.sessionCubit,
    super.key,
  });

  /// Optional BLoC override; defaults to `Injection.getIt<ExploreBloc>()`.
  final ExploreBloc? exploreBloc;

  /// Optional app-wide saved-stays cubit override.
  final SavedStaysCubit? savedStaysCubit;

  /// Optional session cubit override.
  final SessionCubit? sessionCubit;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with WidgetsBindingObserver {
  static const double _maxContentWidth = 1120.0;

  late final ExploreBloc? _exploreBloc;
  late final bool _ownsBloc;
  bool _wasLocationOverlay = false;
  bool _wasFetchingOverlay = false;
  int _lastLocationPromptSeq = 0;
  bool _wasRateLimited = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final ExploreBloc? providedBloc = widget.exploreBloc;
    if (providedBloc != null) {
      _exploreBloc = providedBloc;
      _ownsBloc = false;
    } else if (Injection.getIt.isRegistered<ExploreBloc>()) {
      _exploreBloc = Injection.getIt<ExploreBloc>()
        ..add(const ExploreStarted());
      _ownsBloc = true;
    } else {
      // Isolated auth/profile router tests only register auth/profile DI;
      // render a quiet placeholder when GoRouter briefly rests on /explore.
      _exploreBloc = null;
      _ownsBloc = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _exploreBloc?.add(const ExploreLocationResumeRechecked());
    }
  }

  @override
  void dispose() {
    LoadingOverlay.hide();
    WidgetsBinding.instance.removeObserver(this);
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

  Future<void> _pickDateRange(BuildContext context, ExploreState state) async {
    final DateTime now = DateTime.now();
    final DateTime firstDate = DateTime(now.year, now.month, now.day);
    final DateTime lastDate = firstDate.add(const Duration(days: 365));

    final DateTime effectiveStart =
        state.arrivalDate.isBefore(firstDate) ? firstDate : state.arrivalDate;
    final DateTime rawEnd =
        state.departureDate.isAfter(lastDate) ? lastDate : state.departureDate;
    final DateTime effectiveEnd = rawEnd.isBefore(effectiveStart)
        ? (effectiveStart.add(const Duration(days: 1)).isAfter(lastDate)
            ? lastDate
            : effectiveStart.add(const Duration(days: 1)))
        : rawEnd;

    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: DateTimeRange(
        start: effectiveStart,
        end: effectiveEnd,
      ),
    );
    if (picked == null || !mounted) return;
    _exploreBloc?.add(
      ExploreDatesChanged(
        arrivalDate: picked.start,
        departureDate: picked.end,
      ),
    );
  }

  void _openSearch(
    BuildContext context,
    ExploreState state, {
    DestinationItem? destination,
    StayCategory? category,
    String? sectionTitle,
  }) {
    context.appNavigator.push<void>(
      AppRouteNames.exploreSearch,
      payload: ExploreSearchArgs(
        destination: destination ?? state.activeDestination,
        category: category ?? state.selectedCategory,
        arrivalDate: state.arrivalDate,
        departureDate: state.departureDate,
        sectionTitle: sectionTitle,
      ),
    );
  }

  void _openListingDetail(
    BuildContext context,
    StayListing listing, {
    String? heroTag,
  }) {
    final ExploreState? currentState = _exploreBloc?.state;
    context.appNavigator.push<void>(
      AppRouteNames.listingDetail,
      pathParameters: <String, String>{'id': listing.id},
      payload: ListingDetailArgs(
        stayId: listing.id,
        listing: listing,
        arrivalDate: currentState?.arrivalDate,
        departureDate: currentState?.departureDate,
        heroTag: heroTag,
      ),
    );
  }

  void _openSectionSeeAll(
    BuildContext context,
    ExploreSectionKind section,
  ) {
    context.appNavigator.push<void>(
      AppRouteNames.exploreSection,
      pathParameters: <String, String>{'key': section.routeKey},
      payload: ExploreRouteBlocArgs(exploreBloc: _exploreBloc),
    );
  }

  void _openDestinationsSeeAll(BuildContext context) {
    context.appNavigator.push<void>(
      AppRouteNames.exploreDestinations,
      payload: ExploreRouteBlocArgs(exploreBloc: _exploreBloc),
    );
  }

  void _openGuestLogin(BuildContext context) {
    context.appNavigator.push<void>(
      AppRouteNames.auth,
      queryParameters: const <String, dynamic>{
        AppRoutes.fromQueryParam: AppRoutes.explore,
      },
    );
  }

  String? _firstNameFromSession(SessionState? session) {
    if (session == null || session.tier == AuthTier.guest) return null;
    final String raw = session.user?.displayName.trim() ?? '';
    if (raw.isEmpty) {
      final String email = session.user?.email.trim() ?? '';
      if (!email.contains('@')) return null;
      return email.split('@').first;
    }
    return raw.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    final ExploreBloc? bloc = _exploreBloc;
    if (bloc == null) {
      return const SizedBox.shrink();
    }

    final SavedStaysCubit? savedCubit =
        widget.savedStaysCubit ?? _tryReadBloc<SavedStaysCubit>();
    final SessionCubit? sessionCubit =
        widget.sessionCubit ?? _tryReadBloc<SessionCubit>();

    return BlocProvider<ExploreBloc>.value(
      value: bloc,
      child: BlocListener<ExploreBloc, ExploreState>(
        bloc: bloc,
        listenWhen: (ExploreState prev, ExploreState curr) =>
            prev.isLocationOverlay != curr.isLocationOverlay ||
            prev.isFetchingOverlay != curr.isFetchingOverlay ||
            prev.locationPromptSequence != curr.locationPromptSequence ||
            _isAnyRateLimited(prev) != _isAnyRateLimited(curr),
        listener: (BuildContext listenerContext, ExploreState state) =>
            _handleExploreSideEffects(listenerContext, bloc, state),
        child: _ExploreBody(
          exploreBloc: bloc,
          savedCubit: savedCubit,
          sessionCubit: sessionCubit,
          firstNameFromSession: _firstNameFromSession,
          onCalendarTap: _pickDateRange,
          onSearchTap: _openSearch,
          onSectionSeeAllTap: _openSectionSeeAll,
          onDestinationsSeeAllTap: _openDestinationsSeeAll,
          onListingTap: _openListingDetail,
          onGuestLoginTap: _openGuestLogin,
          maxContentWidth: _maxContentWidth,
        ),
      ),
    );
  }

  static bool _isAnyRateLimited(ExploreState s) =>
      (s.destinations.status == ExploreSectionStatus.failure &&
          s.destinations.errorKey == ExploreErrorKey.rateLimited) ||
      (s.featured.status == ExploreSectionStatus.failure &&
          s.featured.errorKey == ExploreErrorKey.rateLimited) ||
      (s.topRated.status == ExploreSectionStatus.failure &&
          s.topRated.errorKey == ExploreErrorKey.rateLimited) ||
      (s.categoryStays.status == ExploreSectionStatus.failure &&
          s.categoryStays.errorKey == ExploreErrorKey.rateLimited);

  void _handleExploreSideEffects(
    BuildContext listenerContext,
    ExploreBloc bloc,
    ExploreState state,
  ) {
    final AppLocalizations l10n = AppLocalization.of(listenerContext);

    if (state.isLocationOverlay != _wasLocationOverlay ||
        state.isFetchingOverlay != _wasFetchingOverlay) {
      _wasLocationOverlay = state.isLocationOverlay;
      _wasFetchingOverlay = state.isFetchingOverlay;
      if (state.isLocationOverlay) {
        listenerContext.showLoading(message: l10n.exploreCheckingLocation);
      } else if (state.isFetchingOverlay) {
        listenerContext.showLoading(message: l10n.exploreFetchingStays);
      } else {
        listenerContext.hideLoading();
      }
    }

    if (state.locationPromptSequence != _lastLocationPromptSeq &&
        state.locationPromptOutcome != null) {
      _lastLocationPromptSeq = state.locationPromptSequence;
      final LocationPermissionOutcome? outcome = state.locationPromptOutcome;
      if (outcome != null) {
        final String city = state.activeDestination?.name ??
            state.resolvedLocation?.city ??
            'Mumbai';
        final String message = switch (outcome) {
          LocationPermissionOutcome.serviceDisabled =>
            l10n.exploreLocationTurnOnPrompt,
          LocationPermissionOutcome.deniedForever =>
            l10n.exploreLocationPermissionPrompt,
          LocationPermissionOutcome.denied ||
          LocationPermissionOutcome.unavailable =>
            l10n.exploreLocationPermissionDeniedNotice(city),
          LocationPermissionOutcome.granted => '',
        };
        if (message.isNotEmpty) {
          MessageUtils.showWarningToast(listenerContext, message);
        }
      }
    }

    final bool rateLimitedNow = _isAnyRateLimited(state);
    if (rateLimitedNow && !_wasRateLimited) {
      final int? retrySeconds = state.rateLimitRetryAfterSeconds;
      final String message = (retrySeconds != null && retrySeconds > 0)
          ? l10n.exploreErrorRateLimitedWithRetry(retrySeconds)
          : l10n.exploreErrorRateLimited;
      listenerContext.showWarning(
        message,
        actionLabel: l10n.exploreRetry,
        onAction: () => bloc.add(const ExploreRefreshRequested()),
      );
    }
    _wasRateLimited = rateLimitedNow;
  }
}

class _ExploreBody extends StatelessWidget {
  const _ExploreBody({
    required this.exploreBloc,
    required this.savedCubit,
    required this.sessionCubit,
    required this.firstNameFromSession,
    required this.onCalendarTap,
    required this.onSearchTap,
    required this.onSectionSeeAllTap,
    required this.onDestinationsSeeAllTap,
    required this.onListingTap,
    required this.onGuestLoginTap,
    required this.maxContentWidth,
  });

  final ExploreBloc exploreBloc;
  final SavedStaysCubit? savedCubit;
  final SessionCubit? sessionCubit;
  final String? Function(SessionState? session) firstNameFromSession;
  final Future<void> Function(BuildContext, ExploreState) onCalendarTap;
  final void Function(
    BuildContext,
    ExploreState, {
    DestinationItem? destination,
    StayCategory? category,
    String? sectionTitle,
  }) onSearchTap;
  final void Function(BuildContext, ExploreSectionKind) onSectionSeeAllTap;
  final void Function(BuildContext) onDestinationsSeeAllTap;
  final void Function(BuildContext, StayListing, {String? heroTag})
      onListingTap;
  final void Function(BuildContext) onGuestLoginTap;
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final double scale = MediaQuery.textScalerOf(context).scale(1.0);
    final bool useTabletGrid = !context.isCompactLayout;
    final bool useInlineSearchBar = context.usesMasterDetail;
    final double horizontalPadding =
        useTabletGrid ? AppConstants.pagePadding : AppConstants.sectionSpacing;

    String resolveActiveCity(ExploreState s) =>
        s.activeDestination?.name ?? s.resolvedLocation?.city ?? 'Mumbai';

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () async {
          final Future<ExploreState> done = exploreBloc.stream.firstWhere(
            (ExploreState s) => !s.isRefreshing,
          );
          exploreBloc.add(const ExploreRefreshRequested());
          await done;
        },
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxContentWidth),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      AppConstants.sectionSpacing,
                      horizontalPadding,
                      AppConstants.itemSpacing,
                    ),
                    child: BlocSelector<ExploreBloc, ExploreState,
                        (String, ResolvedLocation?, bool, int)>(
                      bloc: exploreBloc,
                      selector: (ExploreState s) => (
                        resolveActiveCity(s),
                        s.resolvedLocation,
                        s.isResolvingLocation,
                        s.nights,
                      ),
                      builder: (
                        BuildContext context,
                        (String, ResolvedLocation?, bool, int) data,
                      ) =>
                          _buildGreeting(
                        context,
                        l10n,
                        exploreBloc.state,
                        data.$1,
                      ),
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: ExplorePinnedSearchHeaderDelegate(
                    textScaleFactor: scale,
                    isInlineBar: useInlineSearchBar,
                    horizontalPadding: horizontalPadding,
                    onSearchTap: () => onSearchTap(context, exploreBloc.state),
                    chips: BlocSelector<ExploreBloc, ExploreState,
                        (List<ExploreFilterCategory>, StayCategory)>(
                      bloc: exploreBloc,
                      selector: (ExploreState s) =>
                          (s.categories, s.selectedCategory),
                      builder: (
                        BuildContext context,
                        (List<ExploreFilterCategory>, StayCategory) data,
                      ) =>
                          ExploreCategoryChips(
                        categories: data.$1,
                        selectedCategory: data.$2,
                        padding: useInlineSearchBar
                            ? EdgeInsets.zero
                            : EdgeInsets.symmetric(
                                horizontal: horizontalPadding,
                              ),
                        onCategorySelected: (StayCategory category) {
                          exploreBloc.add(ExploreCategorySelected(category));
                        },
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppConstants.itemSpacing),
                ),
                // ── Popular Destinations ──────────────────────────────
                SliverToBoxAdapter(
                  child: BlocSelector<ExploreBloc, ExploreState, bool>(
                    bloc: exploreBloc,
                    selector: (ExploreState s) =>
                        s.destinations.status == ExploreSectionStatus.loaded &&
                        s.destinations.items.isNotEmpty,
                    builder: (BuildContext context, bool hasDestinations) =>
                        ExploreSectionHeader(
                      title: l10n.exploreSectionDestinations,
                      horizontalPadding: horizontalPadding,
                      onSeeAllTap: hasDestinations
                          ? () => onDestinationsSeeAllTap(context)
                          : null,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppConstants.itemSpacing),
                ),
                SliverToBoxAdapter(
                  child: BlocSelector<ExploreBloc, ExploreState,
                      ExploreSectionData<DestinationItem>>(
                    bloc: exploreBloc,
                    selector: (ExploreState s) => s.destinations,
                    builder: (
                      BuildContext context,
                      ExploreSectionData<DestinationItem> _,
                    ) =>
                        _buildDestinationsSection(
                      context,
                      l10n,
                      exploreBloc.state,
                      useGrid: useTabletGrid,
                      horizontalPadding: horizontalPadding,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppConstants.pagePadding),
                ),
                // ── Stays with Cached Details (Cache Mode Only) ──────
                SliverToBoxAdapter(
                  child: BlocSelector<ExploreBloc, ExploreState,
                      ExploreSectionData<StayListing>>(
                    bloc: exploreBloc,
                    selector: (ExploreState s) => s.detailPreview,
                    builder: (
                      BuildContext context,
                      ExploreSectionData<StayListing> detailPreview,
                    ) {
                      if (detailPreview.status != ExploreSectionStatus.loaded ||
                          detailPreview.items.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          ExploreSectionHeader(
                            title: l10n.exploreSectionDetailPreview,
                            horizontalPadding: horizontalPadding,
                            onSeeAllTap: () => onSectionSeeAllTap(
                              context,
                              ExploreSectionKind.detailPreview,
                            ),
                          ),
                          const SizedBox(height: AppConstants.itemSpacing),
                          _buildStaySection(
                            context,
                            l10n,
                            detailPreview,
                            ExploreSectionKind.detailPreview,
                            useGrid: useTabletGrid,
                            horizontalPadding: horizontalPadding,
                          ),
                          const SizedBox(height: AppConstants.pagePadding),
                        ],
                      );
                    },
                  ),
                ),
                // ── Featured Stays (Grid on Tablets, Row on Phone) ───
                SliverToBoxAdapter(
                  child:
                      BlocSelector<ExploreBloc, ExploreState, (String, bool)>(
                    bloc: exploreBloc,
                    selector: (ExploreState s) => (
                      resolveActiveCity(s),
                      s.featured.status == ExploreSectionStatus.loaded &&
                          s.featured.items.isNotEmpty,
                    ),
                    builder: (
                      BuildContext context,
                      (String, bool) data,
                    ) =>
                        ExploreSectionHeader(
                      title: l10n.exploreSectionFeatured(data.$1),
                      horizontalPadding: horizontalPadding,
                      onSeeAllTap: data.$2
                          ? () => onSectionSeeAllTap(
                                context,
                                ExploreSectionKind.featured,
                              )
                          : null,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppConstants.itemSpacing),
                ),
                SliverToBoxAdapter(
                  child: BlocSelector<ExploreBloc, ExploreState,
                      ExploreSectionData<StayListing>>(
                    bloc: exploreBloc,
                    selector: (ExploreState s) => s.featured,
                    builder: (
                      BuildContext context,
                      ExploreSectionData<StayListing> featured,
                    ) =>
                        _buildStaySection(
                      context,
                      l10n,
                      featured,
                      ExploreSectionKind.featured,
                      useGrid: useTabletGrid,
                      horizontalPadding: horizontalPadding,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppConstants.pagePadding),
                ),
                // ── Top Rated Stays ──────────────────────────────────
                SliverToBoxAdapter(
                  child: BlocSelector<ExploreBloc, ExploreState, bool>(
                    bloc: exploreBloc,
                    selector: (ExploreState s) =>
                        s.topRated.status == ExploreSectionStatus.loaded &&
                        s.topRated.items.isNotEmpty,
                    builder: (BuildContext context, bool hasTopRated) =>
                        ExploreSectionHeader(
                      title: l10n.exploreSectionTopRated,
                      horizontalPadding: horizontalPadding,
                      onSeeAllTap: hasTopRated
                          ? () => onSectionSeeAllTap(
                                context,
                                ExploreSectionKind.topRated,
                              )
                          : null,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppConstants.itemSpacing),
                ),
                SliverToBoxAdapter(
                  child: BlocSelector<ExploreBloc, ExploreState,
                      ExploreSectionData<StayListing>>(
                    bloc: exploreBloc,
                    selector: (ExploreState s) => s.topRated,
                    builder: (
                      BuildContext context,
                      ExploreSectionData<StayListing> topRated,
                    ) =>
                        _buildStaySection(
                      context,
                      l10n,
                      topRated,
                      ExploreSectionKind.topRated,
                      useGrid: useTabletGrid,
                      horizontalPadding: horizontalPadding,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppConstants.pagePadding),
                ),
                // ── Chip-Filtered Stays (without sort_by) ───────────
                SliverToBoxAdapter(
                  child: BlocSelector<ExploreBloc, ExploreState,
                      (StayCategory, String, bool)>(
                    bloc: exploreBloc,
                    selector: (ExploreState s) => (
                      s.selectedCategory,
                      resolveActiveCity(s),
                      s.categoryStays.status == ExploreSectionStatus.loaded &&
                          s.categoryStays.items.isNotEmpty,
                    ),
                    builder: (
                      BuildContext context,
                      (StayCategory, String, bool) data,
                    ) {
                      final String categoryLabel =
                          AppLocalization.resolveStayCategory(l10n, data.$1);
                      final String thirdSectionTitle =
                          data.$1 == StayCategory.all
                              ? l10n.exploreSectionAllStays(data.$2)
                              : l10n.exploreSectionCategory(
                                  categoryLabel,
                                  data.$2,
                                );
                      return ExploreSectionHeader(
                        title: thirdSectionTitle,
                        horizontalPadding: horizontalPadding,
                        onSeeAllTap: data.$3
                            ? () => onSectionSeeAllTap(
                                  context,
                                  ExploreSectionKind.categoryStays,
                                )
                            : null,
                      );
                    },
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppConstants.itemSpacing),
                ),
                SliverToBoxAdapter(
                  child: BlocSelector<ExploreBloc, ExploreState,
                      ExploreSectionData<StayListing>>(
                    bloc: exploreBloc,
                    selector: (ExploreState s) => s.categoryStays,
                    builder: (
                      BuildContext context,
                      ExploreSectionData<StayListing> categoryStays,
                    ) =>
                        _buildStaySection(
                      context,
                      l10n,
                      categoryStays,
                      ExploreSectionKind.categoryStays,
                      useGrid: useTabletGrid,
                      horizontalPadding: horizontalPadding,
                    ),
                  ),
                ),
                // ── Guest Login Card (Guests Only) ───────────────────
                SliverToBoxAdapter(
                  child: _buildGuestSection(
                    context,
                    horizontalPadding: horizontalPadding,
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppConstants.pagePadding),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGreeting(
    BuildContext context,
    AppLocalizations l10n,
    ExploreState state,
    String activeCity,
  ) {
    if (sessionCubit == null) {
      return ExploreGreetingBanner(
        firstName: null,
        resolvedLocation: state.resolvedLocation,
        activeCityName: activeCity,
        nights: state.nights,
        isResolvingLocation: state.isResolvingLocation,
        cartAction: const CartIconBadge(),
        onRequestLocation: () =>
            exploreBloc.add(const ExploreLocationPermissionRequested()),
        onCalendarTap: () => onCalendarTap(context, state),
        onDefaultCityTap: () =>
            exploreBloc.add(const ExploreDefaultCityTapped()),
      );
    }

    return BlocBuilder<SessionCubit, SessionState>(
      bloc: sessionCubit,
      builder: (BuildContext context, SessionState session) {
        return ExploreGreetingBanner(
          firstName: firstNameFromSession(session),
          resolvedLocation: state.resolvedLocation,
          activeCityName: activeCity,
          nights: state.nights,
          isResolvingLocation: state.isResolvingLocation,
          cartAction: CartIconBadge(sessionCubit: sessionCubit),
          onRequestLocation: () =>
              exploreBloc.add(const ExploreLocationPermissionRequested()),
          onCalendarTap: () => onCalendarTap(context, state),
          onDefaultCityTap: () =>
              exploreBloc.add(const ExploreDefaultCityTapped()),
        );
      },
    );
  }

  Widget _buildDestinationsSection(
    BuildContext context,
    AppLocalizations l10n,
    ExploreState state, {
    required bool useGrid,
    required double horizontalPadding,
  }) {
    final ExploreSectionData<DestinationItem> section = state.destinations;
    return switch (section.status) {
      ExploreSectionStatus.initial ||
      ExploreSectionStatus.loading =>
        ExploreSectionSkeleton(
          isDestination: true,
          horizontalPadding: horizontalPadding,
        ),
      ExploreSectionStatus.failure =>
        section.errorKey == ExploreErrorKey.rateLimited
            ? ExploreSectionEmptyTile(
                message: l10n.exploreEmptyDestinations,
                icon: Icons.travel_explore_rounded,
                horizontalPadding: horizontalPadding,
              )
            : ExploreSectionRetryTile(
                message: AppLocalization.resolveExploreError(
                  l10n,
                  section.errorKey ?? ExploreErrorKey.unknown,
                ),
                horizontalPadding: horizontalPadding,
                onRetry: () => exploreBloc.add(
                  const ExploreSectionRetried(ExploreSectionKind.destinations),
                ),
              ),
      ExploreSectionStatus.loaded => section.items.isEmpty
          ? ExploreSectionEmptyTile(
              message: l10n.exploreEmptyDestinations,
              icon: Icons.travel_explore_rounded,
              horizontalPadding: horizontalPadding,
            )
          : ExploreDestinationsCarousel(
              destinations: section.items
                  .take(AppConstants.exploreSectionPreviewLimit)
                  .toList(growable: false),
              activeDestination: state.activeDestination,
              horizontalPadding: horizontalPadding,
              onDestinationTap: (DestinationItem destination) {
                exploreBloc.add(ExploreDestinationChanged(destination));
              },
              onLocationTap: (_) {
                // Map view for destination coordinates arrives in a future phase.
              },
            ),
    };
  }

  Widget _buildStaySection(
    BuildContext context,
    AppLocalizations l10n,
    ExploreSectionData<StayListing> section,
    ExploreSectionKind kind, {
    required bool useGrid,
    required double horizontalPadding,
  }) {
    return switch (section.status) {
      ExploreSectionStatus.initial ||
      ExploreSectionStatus.loading =>
        ExploreSectionSkeleton(
          horizontalPadding: horizontalPadding,
        ),
      ExploreSectionStatus.failure =>
        section.errorKey == ExploreErrorKey.rateLimited
            ? ExploreSectionEmptyTile(
                message: switch (kind) {
                  ExploreSectionKind.destinations =>
                    l10n.exploreEmptyDestinations,
                  ExploreSectionKind.detailPreview =>
                    l10n.exploreEmptyDetailPreview,
                  ExploreSectionKind.featured => l10n.exploreEmptyFeatured,
                  ExploreSectionKind.topRated => l10n.exploreEmptyTopRated,
                  ExploreSectionKind.categoryStays =>
                    l10n.exploreEmptyCategoryStays,
                },
                horizontalPadding: horizontalPadding,
              )
            : ExploreSectionRetryTile(
                message: AppLocalization.resolveExploreError(
                  l10n,
                  section.errorKey ?? ExploreErrorKey.unknown,
                ),
                horizontalPadding: horizontalPadding,
                onRetry: () => exploreBloc.add(ExploreSectionRetried(kind)),
              ),
      ExploreSectionStatus.loaded => section.items.isEmpty
          ? ExploreSectionEmptyTile(
              message: l10n.exploreEmptySection,
              horizontalPadding: horizontalPadding,
            )
          : () {
              final List<StayListing> previewStays = section.items
                  .take(AppConstants.exploreSectionPreviewLimit)
                  .toList(growable: false);
              String heroTagFor(String stayId) =>
                  'stay_hero_${kind.routeKey}_$stayId';
              return ExploreStayCarousel(
                stays: previewStays,
                savedStaysCubit: savedCubit,
                heroTagBuilder: heroTagFor,
                horizontalPadding: horizontalPadding,
                onStayTap: (StayListing s) =>
                    onListingTap(context, s, heroTag: heroTagFor(s.id)),
              );
            }(),
    };
  }

  Widget _buildGuestSection(
    BuildContext context, {
    required double horizontalPadding,
  }) {
    if (sessionCubit == null) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          AppConstants.pagePadding,
          horizontalPadding,
          0,
        ),
        child: ExploreGuestCard(
          onLoginTap: () => onGuestLoginTap(context),
        ),
      );
    }

    return BlocBuilder<SessionCubit, SessionState>(
      bloc: sessionCubit,
      builder: (BuildContext context, SessionState session) {
        if (session.tier != AuthTier.guest) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            AppConstants.pagePadding,
            horizontalPadding,
            0,
          ),
          child: ExploreGuestCard(
            onLoginTap: () => onGuestLoginTap(context),
          ),
        );
      },
    );
  }
}
