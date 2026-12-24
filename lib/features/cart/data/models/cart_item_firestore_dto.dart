import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/network/dto/base_dto.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Defensive DTO mapping a [CartItem] snapshot between domain entities and
/// Cloud Firestore documents at `users/{uid}/cart/{hotelId}`.
class CartItemFirestoreDto implements BaseDto {
  /// Creates a [CartItemFirestoreDto].
  const CartItemFirestoreDto({
    required this.id,
    required this.hotelId,
    required this.name,
    required this.city,
    required this.country,
    required this.countryCode,
    required this.coverPhotoUrl,
    required this.photoUrls,
    required this.rawReviewScore,
    required this.reviewScoreWord,
    required this.reviewCount,
    required this.propertyClass,
    required this.categoryId,
    required this.arrivalDate,
    required this.departureDate,
    required this.nights,
    required this.adults,
    required this.roomQty,
    required this.nightlyPrice,
    required this.totalPrice,
    required this.currencyCode,
    required this.addedAtMs,
    required this.updatedAtMs,
    this.availableRooms,
    this.excludedChargesAmount,
    this.roomName = '',
    this.bedSummary = '',
    this.maxOccupancyPerRoom = 2,
    this.cancellationSummary = '',
    this.policyNotes = const <String>[],
    this.latitude,
    this.longitude,
  });

  /// Max photo URLs persisted per cart item snapshot.
  static const int maxStoredPhotoUrls = 30;

  /// Max policy bullet points persisted per cart item snapshot.
  static const int maxStoredPolicyNotes = 20;

  /// Builds a normalized Firestore DTO from a domain [CartItem].
  factory CartItemFirestoreDto.fromDomain(CartItem item) {
    final StayListing listing = item.listing;
    final String normalizedCover = _truncate(listing.coverPhotoUrl, 2000);
    final List<String> normalizedPhotos = listing.photoUrls
        .map((String url) => _truncate(url, 2000))
        .where((String url) => url.isNotEmpty)
        .take(maxStoredPhotoUrls)
        .toList(growable: false);
    final List<String> normalizedPolicies = item.policyNotes
        .map((String note) => _truncate(note, 500))
        .where((String note) => note.isNotEmpty)
        .take(maxStoredPolicyNotes)
        .toList(growable: false);
    final String currency = item.currencyCode.trim();
    final int safeAddedAt = item.addedAtMs > 0
        ? item.addedAtMs
        : DateTime.now().toUtc().millisecondsSinceEpoch;
    final int safeUpdatedAt =
        item.updatedAtMs >= safeAddedAt ? item.updatedAtMs : safeAddedAt;
    final int safeAvailable = (item.availableRooms ?? 0).clamp(0, 1000);

    return CartItemFirestoreDto(
      id: item.id.trim(),
      hotelId: item.hotelId.trim(),
      name: _truncate(listing.name, 300),
      city: _truncate(listing.city, 200),
      country: _truncate(listing.country, 200),
      countryCode: _truncate(listing.countryCode, 10),
      coverPhotoUrl: normalizedCover,
      photoUrls: normalizedPhotos,
      rawReviewScore: listing.rawReviewScore.clamp(0.0, 10.0),
      reviewScoreWord: _truncate(listing.reviewScoreWord, 100),
      reviewCount: listing.reviewCount < 0 ? 0 : listing.reviewCount,
      propertyClass: listing.propertyClass.clamp(0, 10),
      categoryId: _truncate(listing.category.genericId ?? 'all', 100),
      arrivalDate: _truncate(item.arrivalDate, 40),
      departureDate: _truncate(item.departureDate, 40),
      nights: item.nights.clamp(1, 3650),
      adults: item.adults.clamp(1, 30),
      roomQty: item.roomQty.clamp(1, 20),
      availableRooms: item.availableRooms == null ? null : safeAvailable,
      nightlyPrice: item.nightlyPrice < 0 ? 0.0 : item.nightlyPrice,
      totalPrice: item.totalPrice < 0 ? 0.0 : item.totalPrice,
      excludedChargesAmount:
          item.excludedChargesAmount != null && item.excludedChargesAmount! >= 0
              ? item.excludedChargesAmount
              : null,
      currencyCode: currency.isEmpty
          ? ApiConfig.defaultCurrencyCode
          : _truncate(currency, 10),
      roomName: _truncate(item.roomName, 300),
      bedSummary: _truncate(item.bedSummary, 200),
      maxOccupancyPerRoom: item.maxOccupancyPerRoom.clamp(1, 30),
      cancellationSummary: _truncate(item.cancellationSummary, 1000),
      policyNotes: normalizedPolicies,
      latitude: listing.latitude,
      longitude: listing.longitude,
      addedAtMs: safeAddedAt,
      updatedAtMs: safeUpdatedAt,
    );
  }

  /// Parses a raw Firestore document map defensively with safe defaults.
  factory CartItemFirestoreDto.fromJson(
    Map<String, dynamic> json, {
    String? fallbackId,
  }) {
    final String rawId = _stringOrEmpty(json['id']);
    final String id = rawId.isNotEmpty ? rawId : (fallbackId?.trim() ?? '');
    final String rawHotelId = _stringOrEmpty(json['hotelId']);
    final String hotelId =
        rawHotelId.isNotEmpty ? rawHotelId : _inferHotelId(id);
    final List<String> photos = _parseStringList(
      json['photoUrls'],
      maxItems: maxStoredPhotoUrls,
    );
    final String rawCover = _stringOrEmpty(json['coverPhotoUrl']);
    final String cover = rawCover.isNotEmpty
        ? rawCover
        : (photos.isNotEmpty ? photos.first : '');
    final double nightly = _parseDouble(json['nightlyPrice']) ?? 0.0;
    final int nights = _parseInt(json['nights']).clamp(1, 3650);
    final double total = _parseDouble(json['totalPrice']) ?? nightly * nights;
    final int addedAt = _parseEpochMs(json['addedAtMs']);
    final int updatedAt = _parseEpochMs(json['updatedAtMs']);
    final int? parsedAvailable = json['availableRooms'] == null
        ? null
        : _parseInt(json['availableRooms']).clamp(0, 1000);
    final double? excluded = _parseDouble(json['excludedChargesAmount']);
    final int rawMaxOcc = _parseInt(json['maxOccupancyPerRoom']);

    return CartItemFirestoreDto(
      id: id,
      hotelId: hotelId,
      name: _stringOrEmpty(json['name']),
      city: _stringOrEmpty(json['city']),
      country: _stringOrEmpty(json['country']),
      countryCode: _stringOrEmpty(json['countryCode']),
      coverPhotoUrl: cover,
      photoUrls: photos,
      rawReviewScore:
          (_parseDouble(json['rawReviewScore']) ?? 0.0).clamp(0.0, 10.0),
      reviewScoreWord: _stringOrEmpty(json['reviewScoreWord']),
      reviewCount: _parseInt(json['reviewCount']) < 0
          ? 0
          : _parseInt(json['reviewCount']),
      propertyClass: _parseInt(json['propertyClass']).clamp(0, 10),
      categoryId: _stringOrEmpty(json['categoryId']).isEmpty
          ? 'all'
          : _stringOrEmpty(json['categoryId']),
      arrivalDate: _stringOrEmpty(json['arrivalDate']),
      departureDate: _stringOrEmpty(json['departureDate']),
      nights: nights,
      adults: _parseInt(json['adults']).clamp(1, 30),
      roomQty: _parseInt(json['roomQty']).clamp(1, 20),
      availableRooms: parsedAvailable,
      nightlyPrice: nightly < 0 ? 0.0 : nightly,
      totalPrice: total < 0 ? 0.0 : total,
      excludedChargesAmount:
          excluded != null && excluded >= 0 ? excluded : null,
      currencyCode: _stringOrEmpty(json['currencyCode']).isEmpty
          ? ApiConfig.defaultCurrencyCode
          : _stringOrEmpty(json['currencyCode']),
      roomName: _stringOrEmpty(json['roomName']),
      bedSummary: _stringOrEmpty(json['bedSummary']),
      maxOccupancyPerRoom: rawMaxOcc < 1 ? 2 : rawMaxOcc.clamp(1, 30),
      cancellationSummary: _stringOrEmpty(json['cancellationSummary']),
      policyNotes: _parseStringList(
        json['policyNotes'],
        maxItems: maxStoredPolicyNotes,
      ),
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      addedAtMs: addedAt,
      updatedAtMs: updatedAt > 0 ? updatedAt : addedAt,
    );
  }

  final String id;
  final String hotelId;
  final String name;
  final String city;
  final String country;
  final String countryCode;
  final String coverPhotoUrl;
  final List<String> photoUrls;
  final double rawReviewScore;
  final String reviewScoreWord;
  final int reviewCount;
  final int propertyClass;
  final String categoryId;
  final String arrivalDate;
  final String departureDate;
  final int nights;
  final int adults;
  final int roomQty;
  final int? availableRooms;
  final double nightlyPrice;
  final double totalPrice;
  final double? excludedChargesAmount;
  final String currencyCode;
  final String roomName;
  final String bedSummary;
  final int maxOccupancyPerRoom;
  final String cancellationSummary;
  final List<String> policyNotes;
  final double? latitude;
  final double? longitude;
  final int addedAtMs;
  final int updatedAtMs;

  /// Converts to domain [CartItem], returning `null` if required identity or
  /// trip dates ([id], [name], [arrivalDate], [departureDate]) are blank.
  CartItem? toDomainOrNull() {
    if (id.isEmpty ||
        name.isEmpty ||
        arrivalDate.isEmpty ||
        departureDate.isEmpty) {
      return null;
    }

    final StayCategory category =
        StayCategory.fromGenericId(categoryId) ?? StayCategory.all;
    final List<String> resolvedPhotos = photoUrls.isNotEmpty
        ? photoUrls
        : (coverPhotoUrl.isNotEmpty
            ? <String>[coverPhotoUrl]
            : const <String>[]);

    final String canonicalId = CartItem.buildCartItemId(
      hotelId: hotelId,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
    );

    return CartItem(
      cartDocId: id != canonicalId ? id : null,
      listing: StayListing(
        id: hotelId,
        name: name,
        city: city,
        country: country,
        countryCode: countryCode,
        coverPhotoUrl: coverPhotoUrl,
        photoUrls: List<String>.unmodifiable(resolvedPhotos),
        ratingOutOfFive:
            StayListing.normalizeTenPointToFiveStar(rawReviewScore),
        rawReviewScore: rawReviewScore,
        reviewScoreWord: reviewScoreWord,
        reviewCount: reviewCount,
        nightlyPrice: nightlyPrice,
        totalPrice: totalPrice,
        currencyCode: currencyCode,
        nights: nights,
        propertyClass: propertyClass,
        category: category,
        checkinDate: arrivalDate,
        checkoutDate: departureDate,
        latitude: latitude,
        longitude: longitude,
      ),
      arrivalDate: arrivalDate,
      departureDate: departureDate,
      nights: nights,
      adults: adults,
      roomQty: roomQty,
      availableRooms: availableRooms,
      nightlyPrice: nightlyPrice,
      totalPrice: totalPrice,
      excludedChargesAmount: excludedChargesAmount,
      roomName: roomName,
      bedSummary: bedSummary,
      maxOccupancyPerRoom: maxOccupancyPerRoom,
      cancellationSummary: cancellationSummary,
      policyNotes: List<String>.unmodifiable(policyNotes),
      addedAtMs: addedAtMs,
      updatedAtMs: updatedAtMs,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'hotelId': hotelId,
      'name': name,
      'city': city,
      'country': country,
      'countryCode': countryCode,
      'coverPhotoUrl': coverPhotoUrl,
      'photoUrls': photoUrls,
      'rawReviewScore': rawReviewScore,
      'reviewScoreWord': reviewScoreWord,
      'reviewCount': reviewCount,
      'propertyClass': propertyClass,
      'categoryId': categoryId,
      'arrivalDate': arrivalDate,
      'departureDate': departureDate,
      'nights': nights,
      'adults': adults,
      'roomQty': roomQty,
      'availableRooms': availableRooms,
      'nightlyPrice': nightlyPrice,
      'totalPrice': totalPrice,
      'excludedChargesAmount': excludedChargesAmount,
      'currencyCode': currencyCode,
      'roomName': roomName,
      'bedSummary': bedSummary,
      'maxOccupancyPerRoom': maxOccupancyPerRoom,
      'cancellationSummary': cancellationSummary,
      'policyNotes': policyNotes,
      'latitude': latitude,
      'longitude': longitude,
      'addedAtMs': addedAtMs,
      'updatedAtMs': updatedAtMs,
    };
  }

  static String _truncate(String value, int maxLength) {
    final String trimmed = value.trim();
    if (trimmed.length <= maxLength) return trimmed;
    return trimmed.substring(0, maxLength);
  }

  static String _inferHotelId(String docId) {
    final Match? match =
        RegExp(r'^(.+)_\d{4}-\d{2}-\d{2}_\d{4}-\d{2}-\d{2}$').firstMatch(docId);
    if (match != null) {
      return match.group(1) ?? docId;
    }
    return docId;
  }

  static String _stringOrEmpty(Object? raw) => raw is String ? raw.trim() : '';

  static List<String> _parseStringList(
    Object? raw, {
    required int maxItems,
  }) {
    if (raw is! List<dynamic>) return const <String>[];
    return raw
        .whereType<String>()
        .map((String s) => s.trim())
        .where((String s) => s.isNotEmpty)
        .take(maxItems)
        .toList(growable: false);
  }

  static double? _parseDouble(Object? raw) {
    if (raw is num && raw.isFinite) return raw.toDouble();
    if (raw is String) {
      final double? parsed = double.tryParse(raw.trim());
      if (parsed != null && parsed.isFinite) return parsed;
    }
    return null;
  }

  static int _parseInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num && raw.isFinite) return raw.round();
    if (raw is String) return int.tryParse(raw.trim()) ?? 0;
    return 0;
  }

  static int _parseEpochMs(Object? raw) {
    if (raw is Timestamp) return raw.millisecondsSinceEpoch;
    if (raw is int) return raw;
    if (raw is num && raw.isFinite) return raw.round();
    return 0;
  }
}
