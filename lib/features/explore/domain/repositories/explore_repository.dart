import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Domain contract fetching Booking.com destinations, filters, and stays.
///
/// Registered as non-singleton (`registerFactory`) in `Injection` per project
/// architecture constraints; every fetch method accepts a [useCache] flag so
/// callers can serve cached JSON responses cleanly or bypass cache on refresh.
abstract interface class ExploreRepository {
  /// Resolves the primary destination for the user's [city] and [country].
  Future<DestinationItem> resolvePrimaryDestination({
    required String city,
    required String country,
    bool useCache = true,
  });

  /// Fetches popular destinations carousel (`searchDestination`) scoped to
  /// [country] / [countryCode] so domestic vs foreign locations stay relevant.
  Future<ExploreFeedResult<DestinationItem>> getPopularDestinations({
    String country = 'India',
    String? countryCode,
    bool useCache = true,
  });

  /// Fetches available property-type categories via `/api/v1/hotels/getFilter`
  /// (`ht_id` bucket) for [destination] and selected date range.
  Future<ExploreFeedResult<ExploreFilterCategory>> getAvailableCategories({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    bool useCache = true,
  });

  /// Fetches Featured stays (`sort_by=popularity`) for [destination] & dates.
  Future<ExploreFeedResult<StayListing>> getFeaturedStays({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    StayCategory category = StayCategory.all,
    bool useCache = true,
  });

  /// Fetches Top Rated stays (`sort_by=bayesian_review_score`) for [destination] & dates.
  Future<ExploreFeedResult<StayListing>> getTopRatedStays({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    StayCategory category = StayCategory.all,
    bool useCache = true,
  });

  /// Fetches stays filtered by a concrete property type (`villas`, `apartments`, etc.).
  Future<ExploreFeedResult<StayListing>> getCategoryStays({
    required DestinationItem destination,
    required DateTime arrivalDate,
    required DateTime departureDate,
    required StayCategory category,
    bool useCache = true,
  });

  /// Clears stored Explore JSON cache files (used for manual force reset/tests).
  Future<void> clearCache();
}
