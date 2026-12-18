import 'package:equatable/equatable.dart';

/// Pure Dart domain entity representing a Booking.com destination returned by
/// `/api/v1/hotels/searchDestination`.
final class DestinationItem extends Equatable {
  /// Creates an immutable [DestinationItem].
  const DestinationItem({
    required this.destId,
    required this.searchType,
    required this.name,
    required this.cityName,
    required this.country,
    required this.countryCode,
    required this.label,
    this.imageUrl,
    this.hotelsCount = 0,
    this.latitude,
    this.longitude,
  });

  /// Booking.com unique destination identifier (e.g. `-2092174` for Mumbai).
  final String destId;

  /// Destination classification used in `searchHotels` (`city`, `district`, `region`).
  final String searchType;

  /// Short destination name returned by the API.
  final String name;

  /// City name (falls back to [name] when API omits `city_name`).
  final String cityName;

  /// Country name (e.g. `India`).
  final String country;

  /// Two-letter ISO country code (`cc1`, e.g. `in`).
  final String countryCode;

  /// Full formatted location label (`Mumbai, Maharashtra, India`).
  final String label;

  /// Optional destination thumbnail URL (`image_url`).
  final String? imageUrl;

  /// Approximate number of available properties returned by Booking.com.
  final int hotelsCount;

  /// Destination center latitude.
  final double? latitude;

  /// Destination center longitude.
  final double? longitude;

  /// Concise `"City, Country"` subtitle when available.
  String get subtitleLabel {
    if (country.trim().isEmpty) return name;
    if (name.toLowerCase() == country.toLowerCase()) return name;
    return '$name, $country';
  }

  @override
  List<Object?> get props => <Object?>[
        destId,
        searchType,
        name,
        cityName,
        country,
        countryCode,
        label,
        imageUrl,
        hotelsCount,
        latitude,
        longitude,
      ];
}
