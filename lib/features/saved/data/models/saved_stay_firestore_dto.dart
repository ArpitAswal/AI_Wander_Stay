import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/network/dto/base_dto.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/domain/entities/saved_stay.dart';

/// Defensive DTO mapping a [SavedStay] snapshot between domain entities and
/// Cloud Firestore documents at `users/{uid}/saved_stays/{stayId}`.
class SavedStayFirestoreDto implements BaseDto {
  /// Creates a [SavedStayFirestoreDto].
  const SavedStayFirestoreDto({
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
    required this.nightlyPrice,
    required this.totalPrice,
    required this.currencyCode,
    required this.nights,
    required this.propertyClass,
    required this.categoryId,
    required this.savedAtMs,
    required this.updatedAtMs,
    this.checkinDate,
    this.checkoutDate,
    this.latitude,
    this.longitude,
    this.accessibilityLabel,
  });

  /// Max photo URLs stored per snapshot (keeps Firestore docs small and fast).
  static const int maxStoredPhotoUrls = 30;

  /// Builds a normalized Firestore DTO from a domain [SavedStay].
  factory SavedStayFirestoreDto.fromDomain(SavedStay entry) {
    final StayListing listing = entry.listing;
    final String normalizedCover = _truncate(listing.coverPhotoUrl, 2000);
    final List<String> normalizedPhotos = listing.photoUrls
        .map((String url) => _truncate(url, 2000))
        .where((String url) => url.isNotEmpty)
        .take(maxStoredPhotoUrls)
        .toList(growable: false);
    final String currency = listing.currencyCode.trim();
    final int safeSavedAt = entry.savedAtMs > 0
        ? entry.savedAtMs
        : DateTime.now().toUtc().millisecondsSinceEpoch;
    final int safeUpdatedAt =
        entry.updatedAtMs >= safeSavedAt ? entry.updatedAtMs : safeSavedAt;

    return SavedStayFirestoreDto(
      id: listing.id.trim(),
      name: _truncate(listing.name, 300),
      city: _truncate(listing.city, 200),
      country: _truncate(listing.country, 200),
      countryCode: _truncate(listing.countryCode, 10),
      coverPhotoUrl: normalizedCover,
      photoUrls: normalizedPhotos,
      rawReviewScore: listing.rawReviewScore.clamp(0.0, 10.0),
      reviewScoreWord: _truncate(listing.reviewScoreWord, 100),
      reviewCount: listing.reviewCount < 0 ? 0 : listing.reviewCount,
      nightlyPrice: listing.nightlyPrice < 0 ? 0.0 : listing.nightlyPrice,
      totalPrice: listing.totalPrice < 0 ? 0.0 : listing.totalPrice,
      currencyCode: currency.isEmpty
          ? ApiConfig.defaultCurrencyCode
          : _truncate(currency, 10),
      nights: listing.nights < 1 ? 1 : listing.nights,
      propertyClass: listing.propertyClass.clamp(0, 10),
      categoryId: _truncate(listing.category.genericId ?? 'all', 100),
      checkinDate: _nullableString(listing.checkinDate),
      checkoutDate: _nullableString(listing.checkoutDate),
      latitude: listing.latitude,
      longitude: listing.longitude,
      accessibilityLabel: _truncateNullable(listing.accessibilityLabel, 1000),
      savedAtMs: safeSavedAt,
      updatedAtMs: safeUpdatedAt,
    );
  }

  /// Parses a raw Firestore document map defensively with safe defaults.
  factory SavedStayFirestoreDto.fromJson(
    Map<String, dynamic> json, {
    String? fallbackId,
  }) {
    final String rawId = _stringOrEmpty(json['id']);
    final String id = rawId.isNotEmpty ? rawId : (fallbackId?.trim() ?? '');
    final List<String> photos = _parseStringList(json['photoUrls']);
    final String rawCover = _stringOrEmpty(json['coverPhotoUrl']);
    final String cover = rawCover.isNotEmpty
        ? rawCover
        : (photos.isNotEmpty ? photos.first : '');
    final double nightly = _parseDouble(json['nightlyPrice']) ?? 0.0;
    final double total = _parseDouble(json['totalPrice']) ?? nightly;
    final int nights = _parseInt(json['nights']);
    final String currency = _stringOrEmpty(json['currencyCode']);
    final int savedAt = _parseEpochMs(json['savedAtMs']);
    final int updatedAt = _parseEpochMs(json['updatedAtMs']);

    return SavedStayFirestoreDto(
      id: id,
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
      nightlyPrice: nightly < 0 ? 0.0 : nightly,
      totalPrice: total < 0 ? 0.0 : total,
      currencyCode: currency.isEmpty ? ApiConfig.defaultCurrencyCode : currency,
      nights: nights < 1 ? 1 : nights,
      propertyClass: _parseInt(json['propertyClass']).clamp(0, 10),
      categoryId: _stringOrEmpty(json['categoryId']).isEmpty
          ? 'all'
          : _stringOrEmpty(json['categoryId']),
      checkinDate: _nullableString(json['checkinDate']),
      checkoutDate: _nullableString(json['checkoutDate']),
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      accessibilityLabel: _nullableString(json['accessibilityLabel']),
      savedAtMs: savedAt,
      updatedAtMs: updatedAt > 0 ? updatedAt : savedAt,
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
  final double nightlyPrice;
  final double totalPrice;
  final String currencyCode;
  final int nights;
  final int propertyClass;
  final String categoryId;
  final String? checkinDate;
  final String? checkoutDate;
  final double? latitude;
  final double? longitude;
  final String? accessibilityLabel;
  final int savedAtMs;
  final int updatedAtMs;

  /// Converts to a domain [SavedStay], returning `null` only when required
  /// identity fields ([id] or [name]) are blank. Allows empty [coverPhotoUrl]
  /// so deep-link saves without gallery photos never vanish.
  SavedStay? toDomainOrNull() {
    if (id.isEmpty || name.isEmpty) return null;
    final StayCategory category =
        StayCategory.fromGenericId(categoryId) ?? StayCategory.all;
    final List<String> resolvedPhotos = photoUrls.isNotEmpty
        ? photoUrls
        : (coverPhotoUrl.isNotEmpty
            ? <String>[coverPhotoUrl]
            : const <String>[]);

    return SavedStay(
      listing: StayListing(
        id: id,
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
        checkinDate: checkinDate,
        checkoutDate: checkoutDate,
        latitude: latitude,
        longitude: longitude,
        accessibilityLabel: accessibilityLabel,
      ),
      savedAtMs: savedAtMs,
      updatedAtMs: updatedAtMs,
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
      'nightlyPrice': nightlyPrice,
      'totalPrice': totalPrice,
      'currencyCode': currencyCode,
      'nights': nights,
      'propertyClass': propertyClass,
      'categoryId': categoryId,
      'checkinDate': checkinDate,
      'checkoutDate': checkoutDate,
      'latitude': latitude,
      'longitude': longitude,
      'accessibilityLabel': accessibilityLabel,
      'savedAtMs': savedAtMs,
      'updatedAtMs': updatedAtMs,
    };
  }

  static String _truncate(String value, int maxLength) {
    final String trimmed = value.trim();
    if (trimmed.length <= maxLength) return trimmed;
    return trimmed.substring(0, maxLength);
  }

  static String _stringOrEmpty(Object? raw) => raw is String ? raw.trim() : '';

  static String? _nullableString(Object? raw) {
    if (raw is! String) return null;
    final String trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String? _truncateNullable(String? raw, int maxLength) {
    final String? normalized = _nullableString(raw);
    if (normalized == null) return null;
    return _truncate(normalized, maxLength);
  }

  static List<String> _parseStringList(Object? raw) {
    if (raw is! List<dynamic>) return const <String>[];
    return raw
        .whereType<String>()
        .map((String s) => s.trim())
        .where((String s) => s.isNotEmpty)
        .take(maxStoredPhotoUrls)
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
