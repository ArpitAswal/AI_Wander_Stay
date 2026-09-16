import '../entities/hotel_search_entity.dart';

/// Abstract contract for searching hotels based on destination and criteria.
///
/// This interface ensures the domain layer is decoupled from the specific
/// implementation details (e.g., Dio, mock data) used in the data layer.
abstract class HotelSearchRepository {
  /// Fetches a list of hotels given a destination ID and search type.
  ///
  /// Optional parameters allow overriding default search constraints like
  /// number of adults, room quantity, price range, currency code, etc.
  Future<BookingHotelEntity> searchHotels({
    required String destId,
    required String searchType,
    required String arrivalDate,
    required String departureDate,
    int adults = 1,
    // String childrenAge = '0,17',
    int roomQty = 1,
    // int pageNumber = 1,
    // String units = 'metric',
    // String temperatureUnit = 'c',
    String languageCode = 'en-us',
    String currencyCode = 'USD',
    // String location = 'US',
    int? priceMin,
    int? priceMax,
  });
}
