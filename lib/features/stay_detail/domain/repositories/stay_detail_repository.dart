import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';

/// Domain contract fetching rich Booking.com property details via
/// `/api/v1/hotels/getHotelDetails`.
abstract interface class StayDetailRepository {
  /// Fetches full property details via `/api/v1/hotels/getHotelDetails`.
  ///
  /// When [useCache] is `true`, matches [hotelId] strictly against cached or
  /// bundled detail payloads and throws `StayDetailsUnavailableException` if
  /// absent instead of spending live RapidAPI quota.
  Future<ExploreFeedResult<StayDetails>> getHotelDetails({
    required String hotelId,
    required DateTime arrivalDate,
    required DateTime departureDate,
    int adults = 1,
    int roomQty = 1,
    StayListing? previewListing,
    bool useCache = true,
  });
}
