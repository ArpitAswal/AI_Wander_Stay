import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:wanderstay/core/storage/json_cache_service.dart';

/// Cache datasource persisting Booking.com RapidAPI JSON payloads inside
/// WanderStay's private sandboxed cache directory (`JsonCacheService`), with
/// optional bundled `rapidAPIJson/` fallback when `useCache == true`.
class ExploreCacheDataSource {
  /// Creates an [ExploreCacheDataSource] backed by [_jsonCacheService].
  ExploreCacheDataSource(
    this._jsonCacheService, {
    AssetBundle? assetBundle,
  }) : _assetBundle = assetBundle ?? rootBundle;

  final JsonCacheService _jsonCacheService;
  final AssetBundle _assetBundle;

  static const String _namespacePrefix = 'explore_';

  /// Cache key for a `searchDestination` query.
  String destinationKey(String query) =>
      '${_namespacePrefix}dest_${query.trim().toLowerCase()}';

  /// Cache key for the aggregated country-scoped popular-destinations list.
  String popularDestinationsKey({String countryKey = 'in'}) {
    final String normalized = countryKey.trim().toLowerCase();
    final String safe = normalized.isEmpty ? 'in' : normalized;
    return '${_namespacePrefix}popular_destinations_$safe';
  }

  /// Cache key for `getFilter` (`ht_id` categories) for a destination & dates.
  String filterKey({
    required String destId,
    required String arrivalDate,
    required String departureDate,
  }) =>
      '${_namespacePrefix}filter_${destId}_${arrivalDate}_$departureDate';

  /// Cache key for `getSortBy` options for a destination & dates.
  String sortByKey({
    required String destId,
    required String arrivalDate,
    required String departureDate,
  }) =>
      '${_namespacePrefix}sortby_${destId}_${arrivalDate}_$departureDate';

  /// Cache key for a `searchHotels` section or paginated search query.
  String hotelsKey({
    required String destId,
    required String sortBy,
    required String categoryKey,
    required String arrivalDate,
    required String departureDate,
    int pageNumber = 1,
    int roomQty = 1,
    int adults = 1,
    String filtersKey = 'none',
  }) {
    final String suffix =
        (pageNumber == 1 && roomQty == 1 && adults == 1 && filtersKey == 'none')
            ? ''
            : '_p${pageNumber}_r${roomQty}_a${adults}_$filtersKey';
    return '${_namespacePrefix}hotels_${destId}_${sortBy}_${categoryKey}_${arrivalDate}_$departureDate$suffix';
  }

  /// Cache key for `/api/v1/hotels/getHotelDetails` scoped by `hotel_id`,
  /// check-in/out dates, adults, and room count.
  String hotelDetailsKey({
    required String hotelId,
    required String arrivalDate,
    required String departureDate,
    int adults = 1,
    int roomQty = 1,
  }) {
    return '${_namespacePrefix}hotel_detail_${hotelId.trim()}_${arrivalDate}_${departureDate}_a${adults}_r$roomQty';
  }

  /// Reads a cached JSON envelope if present.
  Future<JsonCacheEntry?> read(String key) => _jsonCacheService.read(key);

  /// Loads a bundled JSON fixture from [assetPath] (e.g., `rapidAPIJson/*.json`)
  /// when `useCache == true` and on-device cache is empty.
  Future<Map<String, dynamic>?> readBundledFixture(String assetPath) async {
    final Object? decoded = await readBundledJson(assetPath);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  /// Loads any JSON root (`Map` or `List`) from [assetPath] cleanly, returning
  /// `null` if missing or malformed.
  Future<Object?> readBundledJson(String assetPath) async {
    try {
      final String raw = await _assetBundle.loadString(assetPath);
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  /// Saves a raw RapidAPI JSON payload under [key].
  Future<DateTime> write(String key, Object? payload) =>
      _jsonCacheService.write(key, payload);

  /// Deletes all Explore JSON cache files.
  Future<void> clearAll() => _jsonCacheService.clearNamespace(_namespacePrefix);
}
