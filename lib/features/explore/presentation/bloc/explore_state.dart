import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/services/location_service.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Per-section immutable state slice tracking loading, items, cache provenance,
/// and typed error keys independently.
final class ExploreSectionData<T> extends Equatable {
  /// Creates an [ExploreSectionData].
  const ExploreSectionData({
    this.status = ExploreSectionStatus.initial,
    this.items = const <Never>[],
    this.isFromCache = false,
    this.cachedAt,
    this.errorKey,
    this.totalCount = 0,
    this.pageNumber = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreErrorKey,
  });

  /// Section lifecycle phase (`initial`, `loading`, `loaded`, `failure`).
  final ExploreSectionStatus status;

  /// Loaded items for this section.
  final List<T> items;

  /// `true` when items came from local JSON cache (`useCache == true`).
  final bool isFromCache;

  /// Timestamp when cached response was recorded locally.
  final DateTime? cachedAt;

  /// Typed failure key when [status] is [ExploreSectionStatus.failure].
  final ExploreErrorKey? errorKey;

  /// Total items reported by the API (or `items.length` when cached locally).
  final int totalCount;

  /// 1-based page number currently loaded for this section.
  final int pageNumber;

  /// `true` when additional pages exist beyond [pageNumber].
  final bool hasMore;

  /// `true` while fetching an additional page for this section.
  final bool isLoadingMore;

  /// Typed failure key from a failed pagination request.
  final ExploreErrorKey? loadMoreErrorKey;

  /// Display count preferring API [totalCount] when greater than loaded [items].
  int get effectiveTotalCount =>
      totalCount > items.length ? totalCount : items.length;

  /// Returns an updated immutable copy keeping optional error clearing explicit.
  ExploreSectionData<T> copyWith({
    ExploreSectionStatus? status,
    List<T>? items,
    bool? isFromCache,
    DateTime? cachedAt,
    ExploreErrorKey? errorKey,
    bool clearError = false,
    int? totalCount,
    int? pageNumber,
    bool? hasMore,
    bool? isLoadingMore,
    ExploreErrorKey? loadMoreErrorKey,
    bool clearLoadMoreError = false,
  }) {
    return ExploreSectionData<T>(
      status: status ?? this.status,
      items: items ?? this.items,
      isFromCache: isFromCache ?? this.isFromCache,
      cachedAt: cachedAt ?? this.cachedAt,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      totalCount: totalCount ?? this.totalCount,
      pageNumber: pageNumber ?? this.pageNumber,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreErrorKey: clearLoadMoreError
          ? null
          : (loadMoreErrorKey ?? this.loadMoreErrorKey),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        items,
        isFromCache,
        cachedAt,
        errorKey,
        totalCount,
        pageNumber,
        hasMore,
        isLoadingMore,
        loadMoreErrorKey,
      ];
}

/// Complete immutable UI state managed by `ExploreBloc`.
final class ExploreState extends Equatable {
  /// Creates an [ExploreState].
  const ExploreState({
    required this.arrivalDate,
    required this.departureDate,
    this.resolvedLocation,
    this.activeDestination,
    this.selectedCategory = StayCategory.all,
    this.categories = defaultCategories,
    this.destinations = const ExploreSectionData<DestinationItem>(),
    this.detailPreview = const ExploreSectionData<StayListing>(),
    this.featured = const ExploreSectionData<StayListing>(),
    this.topRated = const ExploreSectionData<StayListing>(),
    this.categoryStays = const ExploreSectionData<StayListing>(),
    this.baseStayPool = const <StayListing>[],
    this.baseTotalCount = 0,
    this.baseHasMore = false,
    this.baseIsFromCache = false,
    this.baseCachedAt,
    this.isRefreshing = false,
    this.isResolvingLocation = false,
    this.isLocationOverlay = false,
    this.isFetchingOverlay = false,
    this.locationPromptOutcome,
    this.locationPromptSequence = 0,
    this.rateLimitRetryAfterSeconds,
  });

  /// Default categories shown before `getFilter` completes.
  static const List<ExploreFilterCategory> defaultCategories =
      <ExploreFilterCategory>[
    ExploreFilterCategory(category: StayCategory.all, apiCount: 0),
    ExploreFilterCategory(category: StayCategory.hotels, apiCount: 0),
    ExploreFilterCategory(category: StayCategory.villas, apiCount: 0),
    ExploreFilterCategory(category: StayCategory.apartments, apiCount: 0),
    ExploreFilterCategory(category: StayCategory.resorts, apiCount: 0),
    ExploreFilterCategory(category: StayCategory.holidayHomes, apiCount: 0),
  ];

  /// Selected check-in date passed to Booking.com `searchHotels` (`arrival_date`).
  final DateTime arrivalDate;

  /// Selected check-out date passed to Booking.com `searchHotels` (`departure_date`).
  final DateTime departureDate;

  /// Native OS location result or `India` / `Mumbai` default fallback.
  final ResolvedLocation? resolvedLocation;

  /// Currently active Booking.com destination powering Explore stay sections.
  final DestinationItem? activeDestination;

  /// Active property-type chip filter.
  final StayCategory selectedCategory;

  /// Dynamic `ht_id` property categories loaded from `getFilter`.
  final List<ExploreFilterCategory> categories;

  /// Popular destinations section slice (`searchDestination`).
  final ExploreSectionData<DestinationItem> destinations;

  /// Cache-mode-only subsection listing stays declared under
  /// `data.detailPreviewHotels` that have matching `getHotelDetails.json` data.
  final ExploreSectionData<StayListing> detailPreview;

  /// Featured stays section slice (`sort_by=popularity`).
  final ExploreSectionData<StayListing> featured;

  /// Top rated stays section slice (`sort_by=bayesian_review_score`).
  final ExploreSectionData<StayListing> topRated;

  /// Dedicated property-type showcase section (`All` by default, or selected chip).
  final ExploreSectionData<StayListing> categoryStays;

  /// Raw unfiltered page-1 stay pool fetched once for the active destination,
  /// enabling zero-API-call local category chip filtering.
  final List<StayListing> baseStayPool;

  /// Total stays reported by the base fetch (`meta`).
  final int baseTotalCount;

  /// Whether the base fetch reported additional server pages.
  final bool baseHasMore;

  /// Whether [baseStayPool] came from local JSON cache.
  final bool baseIsFromCache;

  /// Timestamp when [baseStayPool] was cached locally.
  final DateTime? baseCachedAt;

  /// `true` while an explicit pull-to-refresh is in flight.
  final bool isRefreshing;

  /// `true` while resolving OS location permission & primary city.
  final bool isResolvingLocation;

  /// `true` while resolving GPS/reverse-geocoding after the user explicitly
  /// taps `"Use my location"` on an already-loaded Explore feed.
  final bool isLocationOverlay;

  /// `true` while updating Explore sections with `LoadingOverlay` while
  /// keeping already-loaded Explore content visible underneath.
  final bool isFetchingOverlay;

  /// One-shot permission/settings guidance outcome surfaced to the UI when
  /// OS Settings failed to open or Location/Permission remains off on return.
  final LocationPermissionOutcome? locationPromptOutcome;

  /// Monotonic counter ensuring repeated taps surface toast guidance reliably.
  final int locationPromptSequence;

  /// Seconds from `Retry-After` header when a 429 rate-limit error occurs.
  final int? rateLimitRetryAfterSeconds;

  /// Number of nights between [arrivalDate] and [departureDate].
  int get nights => departureDate.difference(arrivalDate).inDays.clamp(1, 365);

  /// Resolves the stay [ExploreSectionData] slice matching [kind].
  ExploreSectionData<StayListing> staySectionFor(ExploreSectionKind kind) {
    return switch (kind) {
      ExploreSectionKind.detailPreview => detailPreview,
      ExploreSectionKind.featured => featured,
      ExploreSectionKind.topRated => topRated,
      ExploreSectionKind.categoryStays ||
      ExploreSectionKind.destinations =>
        categoryStays,
    };
  }

  /// `true` when at least one Explore stay/destination section already rendered
  /// loaded items, allowing updates via overlay instead of clearing UI.
  bool get hasLoadedContent =>
      destinations.status == ExploreSectionStatus.loaded ||
      detailPreview.status == ExploreSectionStatus.loaded ||
      featured.status == ExploreSectionStatus.loaded ||
      topRated.status == ExploreSectionStatus.loaded ||
      categoryStays.status == ExploreSectionStatus.loaded;

  /// `true` when any loaded section is currently served from local JSON cache.
  bool get isAnyFromCache =>
      (destinations.status == ExploreSectionStatus.loaded &&
          destinations.isFromCache) ||
      (detailPreview.status == ExploreSectionStatus.loaded &&
          detailPreview.items.isNotEmpty &&
          detailPreview.isFromCache) ||
      (featured.status == ExploreSectionStatus.loaded &&
          featured.isFromCache) ||
      (topRated.status == ExploreSectionStatus.loaded &&
          topRated.isFromCache) ||
      (categoryStays.status == ExploreSectionStatus.loaded &&
          categoryStays.isFromCache);

  /// Returns an updated immutable copy of [ExploreState].
  ExploreState copyWith({
    DateTime? arrivalDate,
    DateTime? departureDate,
    ResolvedLocation? resolvedLocation,
    DestinationItem? activeDestination,
    StayCategory? selectedCategory,
    List<ExploreFilterCategory>? categories,
    ExploreSectionData<DestinationItem>? destinations,
    ExploreSectionData<StayListing>? detailPreview,
    ExploreSectionData<StayListing>? featured,
    ExploreSectionData<StayListing>? topRated,
    ExploreSectionData<StayListing>? categoryStays,
    List<StayListing>? baseStayPool,
    int? baseTotalCount,
    bool? baseHasMore,
    bool? baseIsFromCache,
    DateTime? baseCachedAt,
    bool? isRefreshing,
    bool? isResolvingLocation,
    bool? isLocationOverlay,
    bool? isFetchingOverlay,
    LocationPermissionOutcome? locationPromptOutcome,
    int? locationPromptSequence,
    bool clearLocationPrompt = false,
    int? rateLimitRetryAfterSeconds,
    bool clearRateLimitRetryAfter = false,
  }) {
    return ExploreState(
      arrivalDate: arrivalDate ?? this.arrivalDate,
      departureDate: departureDate ?? this.departureDate,
      resolvedLocation: resolvedLocation ?? this.resolvedLocation,
      activeDestination: activeDestination ?? this.activeDestination,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      categories: categories ?? this.categories,
      destinations: destinations ?? this.destinations,
      detailPreview: detailPreview ?? this.detailPreview,
      featured: featured ?? this.featured,
      topRated: topRated ?? this.topRated,
      categoryStays: categoryStays ?? this.categoryStays,
      baseStayPool: baseStayPool ?? this.baseStayPool,
      baseTotalCount: baseTotalCount ?? this.baseTotalCount,
      baseHasMore: baseHasMore ?? this.baseHasMore,
      baseIsFromCache: baseIsFromCache ?? this.baseIsFromCache,
      baseCachedAt: baseCachedAt ?? this.baseCachedAt,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isResolvingLocation: isResolvingLocation ?? this.isResolvingLocation,
      isLocationOverlay: isLocationOverlay ?? this.isLocationOverlay,
      isFetchingOverlay: isFetchingOverlay ?? this.isFetchingOverlay,
      locationPromptOutcome: clearLocationPrompt
          ? null
          : (locationPromptOutcome ?? this.locationPromptOutcome),
      locationPromptSequence:
          locationPromptSequence ?? this.locationPromptSequence,
      rateLimitRetryAfterSeconds: clearRateLimitRetryAfter
          ? null
          : (rateLimitRetryAfterSeconds ?? this.rateLimitRetryAfterSeconds),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        arrivalDate,
        departureDate,
        resolvedLocation,
        activeDestination,
        selectedCategory,
        categories,
        destinations,
        detailPreview,
        featured,
        topRated,
        categoryStays,
        baseStayPool,
        baseTotalCount,
        baseHasMore,
        baseIsFromCache,
        baseCachedAt,
        isRefreshing,
        isResolvingLocation,
        isLocationOverlay,
        isFetchingOverlay,
        locationPromptOutcome,
        locationPromptSequence,
        rateLimitRetryAfterSeconds,
      ];
}
