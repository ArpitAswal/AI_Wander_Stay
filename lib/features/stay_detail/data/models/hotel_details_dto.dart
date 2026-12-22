import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/network/dto/base_dto.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';

/// Defensive DTO mapping Booking.com `/api/v1/hotels/getHotelDetails` payloads
/// (`rapidAPIJson/getHotelDetails.json`) into pure Dart [StayDetails].
class HotelDetailsDto implements BaseDto {
  /// Creates a [HotelDetailsDto] from a raw `data` object map.
  const HotelDetailsDto(this.rawData);

  /// Raw Booking.com `data` object inside the `getHotelDetails` envelope.
  final Map<String, dynamic> rawData;

  /// Searches a decoded JSON fixture (either a single envelope
  /// `{"data": {"hotel_id": ...}}` or a list of hotel detail entries) for an
  /// exact [hotelId] match. Returns a normalized envelope `{"data": ...}` when
  /// matched, or `null` if absent.
  static Map<String, dynamic>? findMatchingPayload(
    Object? decoded, {
    required String hotelId,
  }) {
    final String needle = hotelId.trim();
    if (needle.isEmpty || decoded == null) return null;

    if (decoded is Map<String, dynamic>) {
      final Object? inner = decoded['data'];
      if (inner is Map<String, dynamic>) {
        if (_extractHotelId(inner) == needle) {
          return decoded;
        }
        return null;
      }
      if (inner is List<dynamic>) {
        return _searchList(inner, needle);
      }
      if (decoded['hotels'] is List<dynamic>) {
        return _searchList(decoded['hotels'] as List<dynamic>, needle);
      }
      if (_extractHotelId(decoded) == needle) {
        return <String, dynamic>{'data': decoded};
      }
      return null;
    }

    if (decoded is List<dynamic>) {
      return _searchList(decoded, needle);
    }

    return null;
  }

  static Map<String, dynamic>? _searchList(
    List<dynamic> entries,
    String needle,
  ) {
    for (final Object? entry in entries) {
      if (entry is! Map<String, dynamic>) continue;
      final Object? inner = entry['data'];
      if (inner is Map<String, dynamic> && _extractHotelId(inner) == needle) {
        return entry;
      }
      if (_extractHotelId(entry) == needle) {
        return <String, dynamic>{'data': entry};
      }
    }
    return null;
  }

  static String _extractHotelId(Map<String, dynamic> data) =>
      '${data['hotel_id'] ?? data['id'] ?? ''}'.trim();

  /// Maps [rawData] into [StayDetails], returning `null` if mandatory identity
  /// fields (`hotelId` and `name`) are missing.
  StayDetails? toDomainOrNull({
    required int requestedNights,
    StayListing? previewListing,
  }) {
    final String hotelId = _extractHotelId(rawData);
    final String name = _firstNonEmpty(<String>[
      _string(rawData['hotel_name']),
      _string(rawData['hotel_name_trans']),
      previewListing?.name ?? '',
    ]);
    if (hotelId.isEmpty || name.isEmpty) return null;

    final int safeNights = _resolveNights(requestedNights, previewListing);
    final Map<String, dynamic> priceBreakdown = _firstNonEmptyMap(<Object?>[
      rawData['product_price_breakdown'],
      rawData['composite_price_breakdown'],
    ]);
    final Map<String, dynamic> grossAmount =
        _asMap(priceBreakdown['gross_amount']);
    final Map<String, dynamic> grossPerNight =
        _asMap(priceBreakdown['gross_amount_per_night']);
    final Map<String, dynamic> hotelCurrencyAmount =
        _asMap(priceBreakdown['gross_amount_hotel_currency']);

    // Prefer Booking.com's requested-currency gross breakdown, falling back to
    // hotel currency or the list card's preview price when missing.
    final double totalPrice = _double(grossAmount['value']) ??
        _double(hotelCurrencyAmount['value']) ??
        previewListing?.totalPrice ??
        0.0;
    final String currencyCode = _firstNonEmpty(<String>[
      _string(grossAmount['currency']),
      _string(hotelCurrencyAmount['currency']),
      _string(rawData['currency_code']),
      previewListing?.currencyCode ?? '',
      ApiConfig.defaultCurrencyCode,
    ]).toUpperCase();
    final double nightlyPrice = _double(grossPerNight['value']) ??
        (safeNights > 0 && totalPrice > 0
            ? totalPrice / safeNights
            : (previewListing?.nightlyPrice ?? totalPrice));

    final Map<String, dynamic> excludedMap = _firstNonEmptyMap(<Object?>[
      priceBreakdown['excluded_amount'],
      priceBreakdown['excluded_amount_hotel_currency'],
    ]);
    final double? excludedChargesAmount = _double(excludedMap['value']);
    final String excludedRawCurrency = _string(excludedMap['currency']);
    final String? excludedChargesCurrency = excludedRawCurrency.isNotEmpty
        ? excludedRawCurrency.toUpperCase()
        : null;

    final Map<String, dynamic> roomsMap = _asMap(rawData['rooms']);
    final List<String> photoUrls = _extractPhotoUrls(roomsMap, previewListing);
    final List<StayRoomOption> rooms = _extractRooms(
      roomsMap: roomsMap,
      blocks: rawData['block'],
    );

    final double rawScore = previewListing?.rawReviewScore ?? 0.0;
    final double ratingOutOfFive = previewListing?.ratingOutOfFive ??
        StayListing.normalizeTenPointToFiveStar(rawScore);

    return StayDetails(
      hotelId: hotelId,
      name: name,
      category: _inferCategory(
        _string(rawData['accommodation_type_name']),
        fallback: previewListing?.category,
      ),
      address: _firstNonEmpty(<String>[
        _string(rawData['address']),
        _string(rawData['address_trans']),
      ]),
      city: _firstNonEmpty(<String>[
        _string(rawData['city']),
        _string(rawData['city_name_en']),
        _string(rawData['city_trans']),
        previewListing?.city ?? '',
      ]),
      country: _firstNonEmpty(<String>[
        _string(rawData['country_trans']),
        previewListing?.country ?? '',
      ]),
      countryCode: _firstNonEmpty(<String>[
        _string(rawData['countrycode']),
        _string(rawData['cc1']),
        previewListing?.countryCode ?? '',
      ]).toLowerCase(),
      photoUrls: photoUrls,
      ratingOutOfFive: ratingOutOfFive,
      rawReviewScore: rawScore,
      reviewScoreWord: previewListing?.reviewScoreWord ?? '',
      reviewCount: _int(rawData['review_nr']) > 0
          ? _int(rawData['review_nr'])
          : (previewListing?.reviewCount ?? 0),
      nightlyPrice: nightlyPrice,
      totalPrice: totalPrice,
      currencyCode: currencyCode,
      nights: safeNights,
      availableRooms: _int(rawData['available_rooms']),
      isSoldOut: _int(rawData['soldout']) == 1,
      isGeniusDeal: _int(rawData['is_genius_deal']) == 1,
      distanceToCenterKm: _double(rawData['distance_to_cc']),
      latitude: _double(rawData['latitude']) ?? previewListing?.latitude,
      longitude: _double(rawData['longitude']) ?? previewListing?.longitude,
      excludedChargesAmount: excludedChargesAmount,
      excludedChargesCurrency: excludedChargesCurrency,
      amenities: _extractAmenities(),
      importantInfo: _extractImportantInfo(),
      rooms: rooms,
    );
  }

  static StayCategory _inferCategory(
    String rawType, {
    StayCategory? fallback,
  }) {
    final String lower = rawType.trim().toLowerCase();
    if (lower.contains('villa')) return StayCategory.villas;
    if (lower.contains('apartment')) return StayCategory.apartments;
    if (lower.contains('resort')) return StayCategory.resorts;
    if (lower.contains('home') || lower.contains('holiday')) {
      return StayCategory.holidayHomes;
    }
    if (lower.contains('hotel')) return StayCategory.hotels;
    return fallback ?? StayCategory.all;
  }

  int _resolveNights(int requestedNights, StayListing? previewListing) {
    final String? arrival = _nullableString(rawData['arrival_date']);
    final String? departure = _nullableString(rawData['departure_date']);
    if (arrival != null && departure != null) {
      final DateTime? start = DateTime.tryParse(arrival);
      final DateTime? end = DateTime.tryParse(departure);
      if (start != null && end != null) {
        final int diff = end.difference(start).inDays;
        if (diff > 0) return diff;
      }
    }
    if (requestedNights > 0) return requestedNights;
    return previewListing?.nights ?? 1;
  }

  List<String> _extractPhotoUrls(
    Map<String, dynamic> roomsMap,
    StayListing? previewListing,
  ) {
    final List<String> urls = <String>[];
    final Set<String> seen = <String>{};

    void addUrl(String candidate) {
      final String trimmed = candidate.trim();
      if (trimmed.isNotEmpty && seen.add(trimmed)) {
        urls.add(trimmed);
      }
    }

    // Extract high-resolution photos from `rooms[<id>].photos[]` first.
    for (final Object? roomObj in roomsMap.values) {
      if (roomObj is! Map<String, dynamic>) continue;
      final Object? photos = roomObj['photos'];
      if (photos is! List<dynamic>) continue;
      for (final Object? photoObj in photos) {
        if (photoObj is! Map<String, dynamic>) continue;
        final String bestUrl = _firstNonEmpty(<String>[
          _string(photoObj['url_max1280']),
          _string(photoObj['url_max750']),
          _string(photoObj['url_original']),
          _string(photoObj['url_max300']),
        ]);
        addUrl(bestUrl);
      }
    }

    // Merge preview listing photos as backup so cover photography is never lost.
    if (previewListing != null) {
      addUrl(previewListing.coverPhotoUrl);
      for (final String url in previewListing.photoUrls) {
        addUrl(url);
      }
    }

    return List<String>.unmodifiable(urls);
  }

  List<String> _extractAmenities() {
    final List<String> items = <String>[];
    final Set<String> seenKeys = <String>{};

    void addItem(String raw) {
      final String clean = raw.trim();
      if (clean.isEmpty) return;
      final String key = _normalizeAmenityKey(clean);
      if (seenKeys.add(key)) {
        items.add(clean);
      }
    }

    final Object? strip = rawData['property_highlight_strip'];
    if (strip is List<dynamic>) {
      for (final Object? entry in strip) {
        if (entry is Map<String, dynamic>) {
          addItem(_string(entry['name']));
        }
      }
    }

    final Object? benefits = rawData['top_ufi_benefits'];
    if (benefits is List<dynamic>) {
      for (final Object? entry in benefits) {
        if (entry is Map<String, dynamic>) {
          addItem(_string(entry['translated_name']));
        }
      }
    }

    final Map<String, dynamic> block = _asMap(rawData['facilities_block']);
    final Object? rawList = block['facilities'];
    if (rawList is List<dynamic>) {
      for (final Object? entry in rawList) {
        if (entry is Map<String, dynamic>) {
          addItem(_string(entry['name']));
        }
      }
    }

    return List<String>.unmodifiable(items);
  }

  /// Normalizes overlapping labels (`Free parking` vs `Parking`, `Free WiFi` vs
  /// `WiFi` vs `WiFi available in all areas`, `Swimming pool` vs `1 swimming
  /// pool`) so the merged list has zero redundant duplicates.
  static String _normalizeAmenityKey(String raw) {
    String normalized = raw.trim().toLowerCase();
    normalized = normalized.replaceFirst(RegExp(r'^\d+\s+'), '');
    normalized = normalized.replaceFirst(RegExp(r'^free\s+'), '');
    normalized = normalized.replaceAll('available in all areas', '').trim();
    return normalized;
  }

  List<String> _extractImportantInfo() {
    final Object? rawList = rawData['hotel_important_information_with_codes'];
    if (rawList is! List<dynamic>) return const <String>[];
    final List<String> notes = <String>[];
    for (final Object? entry in rawList) {
      if (entry is! Map<String, dynamic>) continue;
      final String phrase = _string(entry['phrase']);
      if (phrase.isNotEmpty) {
        notes.add(phrase);
      }
    }
    return List<String>.unmodifiable(notes);
  }

  List<StayRoomOption> _extractRooms({
    required Map<String, dynamic> roomsMap,
    required Object? blocks,
  }) {
    final List<StayRoomOption> result = <StayRoomOption>[];
    final List<dynamic> blockList =
        blocks is List<dynamic> ? blocks : const <dynamic>[];

    if (blockList.isNotEmpty) {
      for (final Object? blockObj in blockList) {
        if (blockObj is! Map<String, dynamic>) continue;
        final String roomId = '${blockObj['room_id'] ?? ''}'.trim();
        final Map<String, dynamic> roomMeta = _asMap(roomsMap[roomId]);
        final Map<String, dynamic> terms = _asMap(blockObj['paymentterms']);
        final Map<String, dynamic> cancel = _asMap(terms['cancellation']);

        final String name = _firstNonEmpty(<String>[
          _string(blockObj['room_name']),
          _string(blockObj['name_without_policy']),
          _string(blockObj['name']),
        ]);
        if (name.isEmpty) continue;

        result.add(
          StayRoomOption(
            roomId: roomId,
            name: name,
            description: _string(roomMeta['description']),
            isRefundable: _int(blockObj['refundable']) == 1,
            maxOccupancy: _int(blockObj['max_occupancy']),
            roomSizeM2: _int(blockObj['room_surface_in_m2']),
            bedSummary: _extractBedSummary(roomMeta['bed_configurations']),
            cancellationTitle: _string(cancel['type_translation']),
            cancellationDescription: _string(cancel['description']),
          ),
        );
      }
    } else if (roomsMap.isNotEmpty) {
      for (final MapEntry<String, dynamic> entry in roomsMap.entries) {
        final Map<String, dynamic> roomMeta = _asMap(entry.value);
        result.add(
          StayRoomOption(
            roomId: entry.key,
            name: _string(rawData['hotel_name']),
            description: _string(roomMeta['description']),
            isRefundable: false,
            bedSummary: _extractBedSummary(roomMeta['bed_configurations']),
          ),
        );
      }
    }

    return List<StayRoomOption>.unmodifiable(result);
  }

  static String _extractBedSummary(Object? rawConfigs) {
    if (rawConfigs is! List<dynamic>) return '';
    final List<String> parts = <String>[];
    for (final Object? config in rawConfigs) {
      if (config is! Map<String, dynamic>) continue;
      final Object? bedTypes = config['bed_types'];
      if (bedTypes is! List<dynamic>) continue;
      for (final Object? bed in bedTypes) {
        if (bed is! Map<String, dynamic>) continue;
        final String label = _firstNonEmpty(<String>[
          _string(bed['name_with_count']),
          _string(bed['name']),
        ]);
        if (label.isNotEmpty) parts.add(label);
      }
    }
    return parts.join(' · ');
  }

  @override
  Map<String, dynamic> toJson() => rawData;

  static Map<String, dynamic> _asMap(Object? raw) =>
      raw is Map<String, dynamic> ? raw : const <String, dynamic>{};

  static Map<String, dynamic> _firstNonEmptyMap(List<Object?> candidates) {
    for (final Object? candidate in candidates) {
      if (candidate is Map<String, dynamic> && candidate.isNotEmpty) {
        return candidate;
      }
    }
    return const <String, dynamic>{};
  }

  static String _string(Object? raw) => raw is String ? raw.trim() : '';

  static String? _nullableString(Object? raw) {
    final String value = _string(raw);
    return value.isEmpty ? null : value;
  }

  static String _firstNonEmpty(List<String> candidates) {
    for (final String value in candidates) {
      if (value.trim().isNotEmpty) return value.trim();
    }
    return '';
  }

  static int _int(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw.trim()) ?? 0;
    return 0;
  }

  static double? _double(Object? raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw.trim());
    return null;
  }
}
