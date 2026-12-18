import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/network/dto/base_dto.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Defensive DTO mapping Booking.com `/api/v1/hotels/searchHotels` entries
/// (`rapidAPIJson/searchHotels.json`) and locally serialized saved-stay payloads
/// into [StayListing].
class HotelListingDto implements BaseDto {
  /// Creates a [HotelListingDto].
  const HotelListingDto({
    required this.id,
    required this.name,
    required this.city,
    required this.country,
    required this.countryCode,
    required this.coverPhotoUrl,
    required this.photoUrls,
    required this.rawReviewScore,
    required this.reviewScoreWord,
    required this.reviewCount,
    required this.totalPrice,
    required this.nightlyPrice,
    required this.currencyCode,
    required this.nights,
    required this.propertyClass,
    required this.category,
    this.checkinDate,
    this.checkoutDate,
    this.latitude,
    this.longitude,
    this.accessibilityLabel,
  });

  /// Parses an entry from Booking.com `searchHotels` `data.hotels[]`.
  factory HotelListingDto.fromApiJson(
    Map<String, dynamic> json, {
    required String fallbackCity,
    required String fallbackCountry,
    required int requestedNights,
    StayCategory category = StayCategory.all,
  }) {
    final Map<String, dynamic> property = _asMap(json['property']);
    final String rawId = '${json['hotel_id'] ?? property['id'] ?? ''}'.trim();
    final String name = _stringOrEmpty(property['name']);
    final String wishlistCity = _stringOrEmpty(property['wishlistName']);
    final String city = wishlistCity.isNotEmpty ? wishlistCity : fallbackCity;
    final String countryCode = _stringOrEmpty(property['countryCode']);

    final List<String> photos = <String>[];
    final Object? rawPhotos = property['photoUrls'];
    if (rawPhotos is List<dynamic>) {
      for (final Object? entry in rawPhotos) {
        if (entry is String && entry.trim().isNotEmpty) {
          photos.add(entry.trim());
        }
      }
    }

    final Map<String, dynamic> priceBreakdown =
        _asMap(property['priceBreakdown']);
    final Map<String, dynamic> grossPrice =
        _asMap(priceBreakdown['grossPrice']);
    final double total = _parseDouble(grossPrice['value']) ?? 0.0;
    final String grossCurrency = _stringOrEmpty(grossPrice['currency']);
    final String propCurrency = _stringOrEmpty(property['currency']);
    final String currency = grossCurrency.isNotEmpty
        ? grossCurrency
        : (propCurrency.isNotEmpty
            ? propCurrency
            : ApiConfig.defaultCurrencyCode);

    final String? checkinDate = _nullableString(property['checkinDate']);
    final String? checkoutDate = _nullableString(property['checkoutDate']);
    final int nights = _computeNights(
      checkinDate: checkinDate,
      checkoutDate: checkoutDate,
      fallbackNights: requestedNights,
    );
    final double nightly = nights > 0 ? (total / nights) : total;

    return HotelListingDto(
      id: rawId,
      name: name,
      city: city,
      country: fallbackCountry,
      countryCode: countryCode,
      coverPhotoUrl: photos.isNotEmpty ? photos.first : '',
      photoUrls: photos,
      rawReviewScore: _parseDouble(property['reviewScore']) ?? 0.0,
      reviewScoreWord: _stringOrEmpty(property['reviewScoreWord']),
      reviewCount: _parseInt(property['reviewCount']),
      totalPrice: total,
      nightlyPrice: nightly,
      currencyCode: currency,
      nights: nights,
      propertyClass: _parseInt(
        property['accuratePropertyClass'] ?? property['propertyClass'],
      ),
      category: category,
      checkinDate: checkinDate,
      checkoutDate: checkoutDate,
      latitude: _parseDouble(property['latitude']),
      longitude: _parseDouble(property['longitude']),
      accessibilityLabel: _nullableString(json['accessibilityLabel']),
    );
  }

  /// Parses a [StayListing] serialized cleanly into local SQLite `payload_json`.
  factory HotelListingDto.fromSavedJson(Map<String, dynamic> json) {
    final List<String> photos = <String>[];
    final Object? rawPhotos = json['photoUrls'];
    if (rawPhotos is List<dynamic>) {
      for (final Object? entry in rawPhotos) {
        if (entry is String && entry.trim().isNotEmpty) {
          photos.add(entry.trim());
        }
      }
    }
    final String cover = _stringOrEmpty(json['coverPhotoUrl']);
    if (cover.isNotEmpty && !photos.contains(cover)) {
      photos.insert(0, cover);
    }

    return HotelListingDto(
      id: _stringOrEmpty(json['id']),
      name: _stringOrEmpty(json['name']),
      city: _stringOrEmpty(json['city']),
      country: _stringOrEmpty(json['country']),
      countryCode: _stringOrEmpty(json['countryCode']),
      coverPhotoUrl:
          cover.isNotEmpty ? cover : (photos.isNotEmpty ? photos.first : ''),
      photoUrls: photos,
      rawReviewScore: _parseDouble(json['rawReviewScore']) ?? 0.0,
      reviewScoreWord: _stringOrEmpty(json['reviewScoreWord']),
      reviewCount: _parseInt(json['reviewCount']),
      totalPrice: _parseDouble(json['totalPrice']) ?? 0.0,
      nightlyPrice: _parseDouble(json['nightlyPrice']) ?? 0.0,
      currencyCode: _stringOrEmpty(json['currencyCode']).isNotEmpty
          ? _stringOrEmpty(json['currencyCode'])
          : ApiConfig.defaultCurrencyCode,
      nights: (_parseInt(json['nights'])).clamp(1, 365),
      propertyClass: _parseInt(json['propertyClass']),
      category:
          StayCategory.fromGenericId(_nullableString(json['categoryId'])) ??
              StayCategory.all,
      checkinDate: _nullableString(json['checkinDate']),
      checkoutDate: _nullableString(json['checkoutDate']),
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      accessibilityLabel: _nullableString(json['accessibilityLabel']),
    );
  }

  /// Creates a DTO from an existing [StayListing] domain entity.
  factory HotelListingDto.fromDomain(StayListing listing) {
    return HotelListingDto(
      id: listing.id,
      name: listing.name,
      city: listing.city,
      country: listing.country,
      countryCode: listing.countryCode,
      coverPhotoUrl: listing.coverPhotoUrl,
      photoUrls: listing.photoUrls,
      rawReviewScore: listing.rawReviewScore,
      reviewScoreWord: listing.reviewScoreWord,
      reviewCount: listing.reviewCount,
      totalPrice: listing.totalPrice,
      nightlyPrice: listing.nightlyPrice,
      currencyCode: listing.currencyCode,
      nights: listing.nights,
      propertyClass: listing.propertyClass,
      category: listing.category,
      checkinDate: listing.checkinDate,
      checkoutDate: listing.checkoutDate,
      latitude: listing.latitude,
      longitude: listing.longitude,
      accessibilityLabel: listing.accessibilityLabel,
    );
  }

  final String id;
  final String name;
  final String city;
  final String country;
  final String countryCode;
  final String coverPhotoUrl;
  final List<String> photoUrls;
  final double rawReviewScore;
  final String reviewScoreWord;
  final int reviewCount;
  final double totalPrice;
  final double nightlyPrice;
  final String currencyCode;
  final int nights;
  final int propertyClass;
  final StayCategory category;
  final String? checkinDate;
  final String? checkoutDate;
  final double? latitude;
  final double? longitude;
  final String? accessibilityLabel;

  /// Converts to a pure [StayListing], returning `null` if required display
  /// identifiers (`id`, `name`, or `coverPhotoUrl`) are missing.
  StayListing? toDomainOrNull() {
    if (id.isEmpty || name.isEmpty || coverPhotoUrl.isEmpty) return null;
    return StayListing(
      id: id,
      name: name,
      city: city,
      country: country,
      countryCode: countryCode,
      coverPhotoUrl: coverPhotoUrl,
      photoUrls: List<String>.unmodifiable(photoUrls),
      ratingOutOfFive: StayListing.normalizeTenPointToFiveStar(rawReviewScore),
      rawReviewScore: rawReviewScore,
      reviewScoreWord: reviewScoreWord,
      reviewCount: reviewCount,
      nightlyPrice: nightlyPrice,
      totalPrice: totalPrice,
      currencyCode: currencyCode,
      nights: nights,
      propertyClass: propertyClass,
      category: category,
      checkinDate: checkinDate,
      checkoutDate: checkoutDate,
      latitude: latitude,
      longitude: longitude,
      accessibilityLabel: accessibilityLabel,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'city': city,
      'country': country,
      'countryCode': countryCode,
      'coverPhotoUrl': coverPhotoUrl,
      'photoUrls': photoUrls,
      'rawReviewScore': rawReviewScore,
      'reviewScoreWord': reviewScoreWord,
      'reviewCount': reviewCount,
      'totalPrice': totalPrice,
      'nightlyPrice': nightlyPrice,
      'currencyCode': currencyCode,
      'nights': nights,
      'propertyClass': propertyClass,
      'categoryId': category.genericId ?? 'all',
      'checkinDate': checkinDate,
      'checkoutDate': checkoutDate,
      'latitude': latitude,
      'longitude': longitude,
      'accessibilityLabel': accessibilityLabel,
    };
  }

  static int _computeNights({
    required String? checkinDate,
    required String? checkoutDate,
    required int fallbackNights,
  }) {
    if (checkinDate != null && checkoutDate != null) {
      final DateTime? start = DateTime.tryParse(checkinDate);
      final DateTime? end = DateTime.tryParse(checkoutDate);
      if (start != null && end != null) {
        final int diff = end.difference(start).inDays;
        if (diff > 0) return diff;
      }
    }
    return fallbackNights > 0 ? fallbackNights : 1;
  }

  static Map<String, dynamic> _asMap(Object? raw) =>
      raw is Map<String, dynamic> ? raw : const <String, dynamic>{};

  static String _stringOrEmpty(Object? raw) => raw is String ? raw.trim() : '';

  static String? _nullableString(Object? raw) {
    final String value = _stringOrEmpty(raw);
    return value.isEmpty ? null : value;
  }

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
