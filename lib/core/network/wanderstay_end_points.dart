/// Booking.com RapidAPI endpoints used by WanderStay.
///
/// The host and endpoint paths are centralized here so the repository can stay
/// focused on request orchestration and response parsing.
abstract final class ApiEndPoints {
  ApiEndPoints._();

  /// RapidAPI host for the Booking.com DataCrawler API.
  static const String rapidApiHost = 'booking-com15.p.rapidapi.com';

  /// Base HTTPS endpoint for Booking.com requests.
  static const String baseUrl = 'https://$rapidApiHost';

  /// Destination search endpoint.
  static const String searchHotelDestinationEndpoint =
      '$baseUrl/api/v1/hotels/searchDestination';

  /// Hotel search endpoint.
  static const String searchHotelsEndpoint =
      '$baseUrl/api/v1/hotels/searchHotels';
}
