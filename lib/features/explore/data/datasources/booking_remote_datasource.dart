import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/network/dio_client.dart';

/// Remote datasource executing Booking.com RapidAPI (`booking-com15`) requests
/// exclusively through the shared [DioClient].
class BookingRemoteDataSource {
  /// Creates a [BookingRemoteDataSource] backed by [_dioClient].
  const BookingRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  /// Formats a [DateTime] into Booking.com's required `YYYY-MM-DD` date parameter.
  static String formatApiDate(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Calls `GET /api/v1/hotels/searchDestination`.
  Future<Map<String, dynamic>> searchDestination({
    required String query,
    String languageCode = ApiConfig.defaultLanguageCode,
  }) {
    return _dioClient.get(
      ApiConfig.searchDestinationPath,
      queryParameters: <String, dynamic>{
        'query': query.trim(),
        'languagecode': languageCode,
      },
    );
  }

  /// Calls `GET /api/v1/hotels/getFilter`.
  Future<Map<String, dynamic>> getFilter({
    required String destId,
    required String searchType,
    required DateTime arrivalDate,
    required DateTime departureDate,
    String languageCode = ApiConfig.defaultLanguageCode,
  }) {
    return _dioClient.get(
      ApiConfig.getFilterPath,
      queryParameters: <String, dynamic>{
        'dest_id': destId,
        'search_type': searchType,
        'arrival_date': formatApiDate(arrivalDate),
        'departure_date': formatApiDate(departureDate),
        'languagecode': languageCode,
      },
    );
  }

  /// Calls `GET /api/v1/hotels/getSortBy`.
  Future<Map<String, dynamic>> getSortBy({
    required String destId,
    required String searchType,
    required DateTime arrivalDate,
    required DateTime departureDate,
    String languageCode = ApiConfig.defaultLanguageCode,
  }) {
    return _dioClient.get(
      ApiConfig.getSortByPath,
      queryParameters: <String, dynamic>{
        'dest_id': destId,
        'search_type': searchType,
        'arrival_date': formatApiDate(arrivalDate),
        'departure_date': formatApiDate(departureDate),
        'languagecode': languageCode,
      },
    );
  }

  /// Calls `GET /api/v1/hotels/searchHotels`.
  Future<Map<String, dynamic>> searchHotels({
    required String destId,
    required String searchType,
    required DateTime arrivalDate,
    required DateTime departureDate,
    String? sortBy,
    String? categoriesFilter,
    double? priceMin,
    double? priceMax,
    int pageNumber = 1,
    int adults = 1,
    int roomQty = 1,
    String currencyCode = ApiConfig.defaultCurrencyCode,
    String languageCode = ApiConfig.defaultLanguageCode,
  }) {
    return _dioClient.get(
      ApiConfig.searchHotelsPath,
      queryParameters: <String, dynamic>{
        'dest_id': destId,
        'search_type': searchType,
        'arrival_date': formatApiDate(arrivalDate),
        'departure_date': formatApiDate(departureDate),
        'adults': adults,
        'room_qty': roomQty,
        'page_number': pageNumber,
        'currency_code': currencyCode,
        'languagecode': languageCode,
        if (sortBy != null && sortBy.isNotEmpty) 'sort_by': sortBy,
        if (categoriesFilter != null && categoriesFilter.isNotEmpty)
          'categories_filter': categoriesFilter,
        if (priceMin != null) 'price_min': priceMin.round(),
        if (priceMax != null) 'price_max': priceMax.round(),
      },
    );
  }

  /// Calls `GET /api/v1/hotels/getHotelDetails` with required [hotelId],
  /// [arrivalDate], and [departureDate], plus optional [adults] and [roomQty].
  Future<Map<String, dynamic>> getHotelDetails({
    required String hotelId,
    required DateTime arrivalDate,
    required DateTime departureDate,
    int adults = 1,
    int roomQty = 1,
    String currencyCode = ApiConfig.defaultCurrencyCode,
    String languageCode = ApiConfig.defaultLanguageCode,
  }) {
    return _dioClient.get(
      ApiConfig.getHotelDetailsPath,
      queryParameters: <String, dynamic>{
        'hotel_id': hotelId.trim(),
        'arrival_date': formatApiDate(arrivalDate),
        'departure_date': formatApiDate(departureDate),
        'adults': adults,
        'room_qty': roomQty,
        'units': 'metric',
        'temperature_unit': 'c',
        'currency_code': currencyCode,
        'languagecode': languageCode,
      },
    );
  }
}
