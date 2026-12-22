/// Booking.com `ht_id` property-type filters exposed as Explore quick chips.
///
/// IDs match the exact `genericId` values returned by
/// `/api/v1/hotels/getFilter` (`rapidAPIJson/getFilter.json`).
enum StayCategory {
  /// No property-type filter applied; shows all stay types.
  all(genericId: null),

  /// Booking.com Hotels (`property_type::204`).
  hotels(genericId: 'property_type::204'),

  /// Booking.com Villas (`property_type::213`).
  villas(genericId: 'property_type::213'),

  /// Booking.com Apartments (`property_type::201`).
  apartments(genericId: 'property_type::201'),

  /// Booking.com Resorts (`property_type::206`).
  resorts(genericId: 'property_type::206'),

  /// Booking.com Holiday Homes (`property_type::220`).
  holidayHomes(genericId: 'property_type::220');

  const StayCategory({required this.genericId});

  /// Exact `categories_filter` query ID passed to Booking.com `searchHotels`,
  /// or `null` for [all].
  final String? genericId;

  /// Resolves a [StayCategory] from a Booking.com `genericId`, returning `null`
  /// for unsupported categories.
  static StayCategory? fromGenericId(String? id) {
    if (id == null || id.trim().isEmpty) return null;
    for (final StayCategory category in StayCategory.values) {
      if (category.genericId == id) return category;
    }
    return null;
  }
}

/// Independent feed sections rendered on `ExploreScreen` so each section can
/// show skeletons or retry independently.
enum ExploreSectionKind {
  /// Popular cities horizontal carousel (`searchDestination`).
  destinations,

  /// Featured stays (`sort_by=popularity`, grid on tablets).
  featured,

  /// Top rated stays (`sort_by=bayesian_review_score`).
  topRated,

  /// Filtered category stays (`categories_filter=property_type::...`, e.g. Villas/Apartments).
  categoryStays,

  /// Cache-mode-only subsection listing stays from `data.detailPreviewHotels`
  /// that have matching `getHotelDetails.json` entries for testing detail views.
  detailPreview;

  /// Canonical URL segment key used by `/explore/section/:key`.
  String get routeKey => switch (this) {
        ExploreSectionKind.destinations => 'destinations',
        ExploreSectionKind.featured => 'featured',
        ExploreSectionKind.topRated => 'topRated',
        ExploreSectionKind.categoryStays => 'categoryStays',
        ExploreSectionKind.detailPreview => 'detailPreview',
      };

  /// Parses a `/explore/section/:key` route parameter into a stay
  /// [ExploreSectionKind], defaulting safely to [featured] for unknown keys.
  static ExploreSectionKind fromStayRouteKey(String? rawKey) {
    final String normalized = (rawKey ?? '').trim().toLowerCase();
    return switch (normalized) {
      'toprated' || 'top_rated' || 'top-rated' => ExploreSectionKind.topRated,
      'categorystays' ||
      'category_stays' ||
      'category-stays' ||
      'category' =>
        ExploreSectionKind.categoryStays,
      'detailpreview' ||
      'detail_preview' ||
      'detail-preview' =>
        ExploreSectionKind.detailPreview,
      _ => ExploreSectionKind.featured,
    };
  }
}

/// Per-section async load status inside `ExploreState`.
enum ExploreSectionStatus {
  /// Not yet loaded.
  initial,

  /// Loading skeleton active.
  loading,

  /// Loaded items ready (from JSON cache or live API).
  loaded,

  /// Section failed and displays an inline retry tile.
  failure,
}

/// Locale-independent Explore error keys resolved via `AppLocalization`.
enum ExploreErrorKey {
  /// No internet connectivity (`NoConnectionApiException`).
  noConnection,

  /// Request exceeded timeout (`NetworkTimeoutApiException`).
  timeout,

  /// RapidAPI quota/rate-limit hit (`RateLimitApiException`, HTTP 429).
  rateLimited,

  /// RapidAPI key missing from build environment (`MissingApiKeyException`).
  missingApiKey,

  /// API credentials rejected (`UnauthorizedApiException`).
  unauthorized,

  /// Upstream server failure (`ServerApiException`).
  serverError,

  /// Requested stay details are absent from cache while `useCache` is active.
  detailsUnavailable,

  /// Fallback unexpected network/parse error.
  unknown,
}

/// Lifecycle phase of `StayDetailBloc` when loading `Get Hotel Details`.
enum StayDetailStatus {
  /// Not yet requested.
  initial,

  /// Fetching hotel details from cache or RapidAPI.
  loading,

  /// Detailed stay data is ready to display.
  loaded,

  /// Requested `hotel_id` is unavailable in cache mode (`useCache == true`).
  unavailable,

  /// Network, rate-limit (429), or server failure occurred.
  failure,
}
