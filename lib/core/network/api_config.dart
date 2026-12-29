/// Centralized RapidAPI (`booking-com15` by DataCrawler) endpoints, HTTP header
/// names, and non-UI Explore API defaults (`CLAUDE.md` §3 & §11).
///
/// Kept completely separate from `AppConstants` (UI math) and `FirestorePaths`.
abstract final class ApiConfig {
  /// RapidAPI host header required by `booking-com15`.
  static const String rapidApiHost = 'booking-com15.p.rapidapi.com';

  /// Base HTTPS URL for all `booking-com15` endpoints.
  static const String baseUrl = 'https://$rapidApiHost';

  /// Header name carrying the RapidAPI subscription key.
  static const String headerRapidApiKey = 'X-RapidAPI-Key';

  /// Header name carrying [rapidApiHost].
  static const String headerRapidApiHost = 'X-RapidAPI-Host';

  /// RapidAPI key supplied via `--dart-define=RAPIDAPI_KEY=...` or `--dart-define-from-file=.env`.
  static const String rapidApiKey = String.fromEnvironment('RAPIDAPI_KEY');

  /// Razorpay publishable Key ID (`rzp_test_...` or `rzp_live_...`) injected
  /// at compile time via `--dart-define=RAZORPAY_KEY_ID=...` or
  /// `--dart-define-from-file=.env` (never embed Razorpay Key Secret in client builds).
  static const String razorpayKeyId = String.fromEnvironment('RAZORPAY_KEY_ID');

  /// HTTPS base URL for the WanderStay Razorpay payment backend (deployed on
  /// Vercel or Render) that creates `order_id`s and verifies HMAC signatures.
  static const String paymentApiBaseUrl =
      String.fromEnvironment('PAYMENT_API_BASE_URL');

  /// Endpoint creating a Razorpay Order (`POST /api/razorpay/orders`).
  static const String razorpayCreateOrderPath = '/api/razorpay/orders';

  /// Endpoint verifying `{orderId, paymentId, signature}` (`POST /api/razorpay/verify`).
  static const String razorpayVerifyPaymentPath = '/api/razorpay/verify';

  // ── Booking.com RapidAPI Endpoints ─────────────────────────────────────────

  /// Resolves a city/location query into `dest_id` and `search_type`.
  static const String searchDestinationPath =
      '/api/v1/hotels/searchDestination';

  /// Searches available stays for a `dest_id`, `search_type`, and date window.
  static const String searchHotelsPath = '/api/v1/hotels/searchHotels';

  /// Fetches dynamic filter buckets (`ht_id` / `property_type::...`, review scores).
  static const String getFilterPath = '/api/v1/hotels/getFilter';

  /// Fetches valid `sort_by` IDs (`popularity`, `bayesian_review_score`, etc.).
  static const String getSortByPath = '/api/v1/hotels/getSortBy';

  /// Fetches full property overview, facilities, policies, and room options
  /// for a single `hotel_id` + date window (`Get Hotel Details`).
  static const String getHotelDetailsPath = '/api/v1/hotels/getHotelDetails';

  // ── Default Location & Query Fallbacks ─────────────────────────────────────

  /// Default country used when native OS location permission is denied or unavailable.
  static const String defaultCountry = 'India';

  /// Default city used when native OS location permission is denied or unavailable.
  static const String defaultCity = 'Mumbai';

  /// Curated destination queries used to populate Popular Destinations cleanly
  /// Country-aware fallback city queries used when `searchDestination` on the
  /// raw country name yields fewer than two in-country destinations (e.g.,
  /// `searchDestination?query=India` returns substring hits outside India).
  static const Map<String, List<String>> popularCitiesByCountry =
      <String, List<String>>{
    'in': <String>['Mumbai', 'Goa', 'New Delhi', 'Jaipur', 'Bengaluru'],
    'india': <String>['Mumbai', 'Goa', 'New Delhi', 'Jaipur', 'Bengaluru'],
    'ae': <String>['Dubai', 'Abu Dhabi', 'Sharjah'],
    'united arab emirates': <String>['Dubai', 'Abu Dhabi', 'Sharjah'],
    'us': <String>['New York', 'Miami', 'Los Angeles', 'Chicago'],
    'united states': <String>['New York', 'Miami', 'Los Angeles', 'Chicago'],
    'gb': <String>['London', 'Edinburgh', 'Manchester'],
    'united kingdom': <String>['London', 'Edinburgh', 'Manchester'],
    'fr': <String>['Paris', 'Nice', 'Lyon'],
    'france': <String>['Paris', 'Nice', 'Lyon'],
    'jp': <String>['Tokyo', 'Kyoto', 'Osaka'],
    'japan': <String>['Tokyo', 'Kyoto', 'Osaka'],
    'au': <String>['Sydney', 'Melbourne', 'Brisbane'],
    'australia': <String>['Sydney', 'Melbourne', 'Brisbane'],
  };

  /// Resolves representative cities for [country] or [countryCode], defaulting
  /// to Indian destinations when unmapped.
  static List<String> popularCitiesForCountry({
    required String country,
    String? countryCode,
  }) {
    final String codeKey = (countryCode ?? '').trim().toLowerCase();
    if (codeKey.isNotEmpty && popularCitiesByCountry.containsKey(codeKey)) {
      return popularCitiesByCountry[codeKey]!;
    }
    final String nameKey = country.trim().toLowerCase();
    if (nameKey.isNotEmpty && popularCitiesByCountry.containsKey(nameKey)) {
      return popularCitiesByCountry[nameKey]!;
    }
    return popularCitiesByCountry['in']!;
  }

  /// Default currency requested from `searchHotels`.
  static const String defaultCurrencyCode = 'USD';

  /// Default API language code for structured Booking.com payloads.
  static const String defaultLanguageCode = 'en-us';

  /// Default `sort_by` ID for the Featured section (`getSortBy.json`).
  static const String sortByPopularity = 'popularity';

  /// Default `sort_by` ID for the Top Rated section (`getSortBy.json`).
  static const String sortByBestReviewed = 'bayesian_review_score';

  /// HTTP connection timeout duration in seconds.
  static const int connectTimeoutSeconds = 15;

  /// HTTP response receive timeout duration in seconds.
  static const int receiveTimeoutSeconds = 20;

  /// Maximum automatic retries for transient `GET` failures (timeouts / 5xx).
  static const int maxRetries = 2;

  /// Bundled JSON fixture paths used as offline/dev fallback when `useCache`
  /// is `true` and device cache has not yet been populated.
  static const String bundledSearchDestinationAsset =
      'rapidAPIJson/searchDestination.json';

  /// Bundled `getFilter` fixture path.
  static const String bundledGetFilterAsset = 'rapidAPIJson/getFilter.json';

  /// Bundled `searchHotels` fixture path.
  static const String bundledSearchHotelsAsset =
      'rapidAPIJson/searchHotels.json';

  /// Bundled `getSortBy` fixture path.
  static const String bundledGetSortByAsset = 'rapidAPIJson/getSortBy.json';

  /// Bundled `getHotelDetails` fixture path used when `useCache` is `true`
  /// and device cache does not yet hold the requested `hotel_id`.
  static const String bundledGetHotelDetailsAsset =
      'rapidAPIJson/getHotelDetails.json';
}
