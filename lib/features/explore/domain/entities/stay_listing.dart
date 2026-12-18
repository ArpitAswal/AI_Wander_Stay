import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';

/// Pure Dart domain entity representing an overnight stay returned by Booking.com
/// `/api/v1/hotels/searchHotels`.
///
/// Converts Booking.com's `0–10` review score into WanderStay's `0–5 ★` rating
/// scale and computes nightly pricing from stay-total `grossPrice / nights`.
final class StayListing extends Equatable {
  /// Creates an immutable [StayListing].
  const StayListing({
    required this.id,
    required this.name,
    required this.city,
    required this.country,
    required this.countryCode,
    required this.coverPhotoUrl,
    required this.photoUrls,
    required this.ratingOutOfFive,
    required this.rawReviewScore,
    required this.reviewScoreWord,
    required this.reviewCount,
    required this.nightlyPrice,
    required this.totalPrice,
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

  /// Booking.com `hotel_id` string.
  final String id;

  /// Stay/hotel display title (`property.name`).
  final String name;

  /// Destination city or `wishlistName` associated with this listing.
  final String city;

  /// Country label associated with the queried destination.
  final String country;

  /// Two-letter ISO country code (`property.countryCode`).
  final String countryCode;

  /// Cover image URL (`photoUrls.first`).
  final String coverPhotoUrl;

  /// Full gallery URLs returned on the listing card.
  final List<String> photoUrls;

  /// Normalized 0–5 star score (`(rawReviewScore / 2).clamp(0, 5)` rounded to 1 decimal).
  final double ratingOutOfFive;

  /// Original Booking.com 0–10 `reviewScore`.
  final double rawReviewScore;

  /// Qualitative score label from API (`Excellent`, `Very Good`, `Pleasant`, etc.).
  final String reviewScoreWord;

  /// Total guest review volume (`property.reviewCount`).
  final int reviewCount;

  /// Calculated nightly rate (`totalPrice / max(1, nights)`).
  final double nightlyPrice;

  /// Gross price returned by `priceBreakdown.grossPrice.value`.
  final double totalPrice;

  /// Currency code from `priceBreakdown.grossPrice.currency` (`USD`, `AED`, `INR`).
  final String currencyCode;

  /// Number of nights represented by [totalPrice].
  final int nights;

  /// Official property star class (`0–5`).
  final int propertyClass;

  /// Local/queried [StayCategory] tag (`hotels`, `villas`, `apartments`, etc.).
  final StayCategory category;

  /// Selected check-in date string (`YYYY-MM-DD`).
  final String? checkinDate;

  /// Selected check-out date string (`YYYY-MM-DD`).
  final String? checkoutDate;

  /// Property latitude for future map view.
  final double? latitude;

  /// Property longitude for future map view.
  final double? longitude;

  /// Optional accessibility summary string returned by Booking.com.
  final String? accessibilityLabel;

  /// Converts a Booking.com `0–10` review score into a rounded `0.0–5.0` rating.
  static double normalizeTenPointToFiveStar(double rawScore) {
    if (rawScore <= 0) return 0.0;
    final double normalized = (rawScore / 2.0).clamp(0.0, 5.0);
    return (normalized * 10).roundToDouble() / 10.0;
  }

  /// Formatted `"City, Country"` (or uppercased country code fallback).
  String get locationLabel {
    final String cleanCity = city.trim();
    final String cleanCountry = country.trim().isNotEmpty
        ? country.trim()
        : countryCode.trim().toUpperCase();
    if (cleanCity.isNotEmpty && cleanCountry.isNotEmpty) {
      return '$cleanCity, $cleanCountry';
    }
    return cleanCity.isNotEmpty ? cleanCity : cleanCountry;
  }

  /// Whether at least one valid rating exists.
  bool get hasRating => ratingOutOfFive > 0.0;

  /// Returns an updated copy with optional field overrides.
  StayListing copyWith({
    StayCategory? category,
    String? city,
    String? country,
  }) {
    return StayListing(
      id: id,
      name: name,
      city: city ?? this.city,
      country: country ?? this.country,
      countryCode: countryCode,
      coverPhotoUrl: coverPhotoUrl,
      photoUrls: photoUrls,
      ratingOutOfFive: ratingOutOfFive,
      rawReviewScore: rawReviewScore,
      reviewScoreWord: reviewScoreWord,
      reviewCount: reviewCount,
      nightlyPrice: nightlyPrice,
      totalPrice: totalPrice,
      currencyCode: currencyCode,
      nights: nights,
      propertyClass: propertyClass,
      category: category ?? this.category,
      checkinDate: checkinDate,
      checkoutDate: checkoutDate,
      latitude: latitude,
      longitude: longitude,
      accessibilityLabel: accessibilityLabel,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        name,
        city,
        country,
        countryCode,
        coverPhotoUrl,
        photoUrls,
        ratingOutOfFive,
        rawReviewScore,
        reviewScoreWord,
        reviewCount,
        nightlyPrice,
        totalPrice,
        currencyCode,
        nights,
        propertyClass,
        category,
        checkinDate,
        checkoutDate,
        latitude,
        longitude,
        accessibilityLabel,
      ];
}
