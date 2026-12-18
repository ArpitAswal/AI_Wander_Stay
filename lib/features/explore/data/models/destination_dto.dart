import 'package:wanderstay/core/network/dto/base_dto.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';

/// Defensive DTO mapping items from Booking.com `/api/v1/hotels/searchDestination`
/// (`rapidAPIJson/searchDestination.json`) into [DestinationItem].
class DestinationDto implements BaseDto {
  /// Creates a [DestinationDto].
  const DestinationDto({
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

  /// Parses an item from Booking.com `searchDestination` `data[]`.
  factory DestinationDto.fromJson(Map<String, dynamic> json) {
    final String rawName = _stringOrEmpty(json['name']);
    final String rawCity = _stringOrEmpty(json['city_name']);
    final String rawSearchType = _stringOrEmpty(json['search_type']);
    final String rawDestType = _stringOrEmpty(json['dest_type']);
    final String? rawImg = json['image_url'] as String?;

    return DestinationDto(
      destId: '${json['dest_id'] ?? ''}'.trim(),
      searchType: rawSearchType.isNotEmpty
          ? rawSearchType
          : (rawDestType.isNotEmpty ? rawDestType : 'city'),
      name: rawName.isNotEmpty ? rawName : rawCity,
      cityName: rawCity.isNotEmpty ? rawCity : rawName,
      country: _stringOrEmpty(json['country']),
      countryCode: _stringOrEmpty(json['cc1']),
      label: _stringOrEmpty(json['label']).isNotEmpty
          ? _stringOrEmpty(json['label'])
          : rawName,
      imageUrl:
          (rawImg == null || rawImg.trim().isEmpty) ? null : rawImg.trim(),
      hotelsCount: _parseInt(json['hotels'] ?? json['nr_hotels']),
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
    );
  }

  /// Booking.com `dest_id`.
  final String destId;

  /// Query classification (`city`, `district`, `airport`).
  final String searchType;

  /// Display name.
  final String name;

  /// City name (`city_name`).
  final String cityName;

  /// Full country name (`country`).
  final String country;

  /// Two-letter country code (`cc1`).
  final String countryCode;

  /// Formatted label (`label`).
  final String label;

  /// Optional image thumbnail URL (`image_url`).
  final String? imageUrl;

  /// Available property count (`hotels` / `nr_hotels`).
  final int hotelsCount;

  /// Destination latitude.
  final double? latitude;

  /// Destination longitude.
  final double? longitude;

  /// Converts to [DestinationItem] when essential fields (`destId` & `name`) exist.
  DestinationItem? toDomainOrNull() {
    if (destId.isEmpty || name.isEmpty) return null;
    return DestinationItem(
      destId: destId,
      searchType: searchType,
      name: name,
      cityName: cityName,
      country: country,
      countryCode: countryCode,
      label: label,
      imageUrl: imageUrl,
      hotelsCount: hotelsCount,
      latitude: latitude,
      longitude: longitude,
    );
  }

  /// Selects the strongest city match for [city] & [country], preferring
  /// `search_type == 'city'` and matching country so substring collisions
  /// (e.g. `"India"` -> `"Indianapolis, United States"`) are avoided cleanly.
  static DestinationItem? pickBestMatch(
    List<DestinationDto> dtos, {
    required String city,
    String? country,
  }) {
    final List<DestinationItem> items = dtos
        .map((DestinationDto d) => d.toDomainOrNull())
        .whereType<DestinationItem>()
        .toList(growable: false);
    if (items.isEmpty) return null;

    final String targetCity = city.trim().toLowerCase();
    final String targetCountry = (country ?? '').trim().toLowerCase();

    int score(DestinationItem item) {
      int value = 0;
      if (targetCountry.isNotEmpty &&
          item.country.trim().toLowerCase() == targetCountry) {
        value += 200;
      }
      if (targetCity.isNotEmpty &&
          (item.cityName.trim().toLowerCase() == targetCity ||
              item.name.trim().toLowerCase() == targetCity)) {
        value += 120;
      }
      final String type = item.searchType.toLowerCase();
      if (type == 'city') {
        value += 50;
      } else if (type == 'region') {
        value += 25;
      } else if (type == 'airport') {
        value -= 40;
      }
      return value;
    }

    DestinationItem best = items.first;
    int bestScore = score(best);
    for (final DestinationItem item in items.skip(1)) {
      final int currentScore = score(item);
      if (currentScore > bestScore) {
        best = item;
        bestScore = currentScore;
      }
    }
    return best;
  }

  @override
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'dest_id': destId,
      'search_type': searchType,
      'name': name,
      'city_name': cityName,
      'country': country,
      'cc1': countryCode,
      'label': label,
      'image_url': imageUrl,
      'hotels': hotelsCount,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  static String _stringOrEmpty(Object? raw) => raw is String ? raw.trim() : '';

  static int _parseInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw.trim()) ?? 0;
    return 0;
  }

  static double? _parseDouble(Object? raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw.trim());
    return null;
  }
}
