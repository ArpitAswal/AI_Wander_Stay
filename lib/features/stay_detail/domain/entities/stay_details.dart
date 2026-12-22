import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Pure Dart domain entity representing rich room, amenity, policy, and price
/// details returned by Booking.com `/api/v1/hotels/getHotelDetails`.
final class StayDetails extends Equatable {
  /// Creates an immutable [StayDetails] model.
  const StayDetails({
    required this.hotelId,
    required this.name,
    required this.address,
    required this.city,
    required this.country,
    required this.countryCode,
    required this.photoUrls,
    required this.ratingOutOfFive,
    required this.rawReviewScore,
    required this.reviewScoreWord,
    required this.reviewCount,
    required this.nightlyPrice,
    required this.totalPrice,
    required this.currencyCode,
    required this.nights,
    required this.availableRooms,
    required this.isSoldOut,
    required this.isGeniusDeal,
    this.category = StayCategory.all,
    this.distanceToCenterKm,
    this.latitude,
    this.longitude,
    this.excludedChargesAmount,
    this.excludedChargesCurrency,
    this.amenities = const <String>[],
    this.importantInfo = const <String>[],
    this.rooms = const <StayRoomOption>[],
  });

  /// Booking.com `hotel_id`.
  final String hotelId;

  /// Stay/hotel display name (`hotel_name`).
  final String name;

  /// Property category inferred from `accommodation_type_name` or preview card.
  final StayCategory category;

  /// Street/area address (`address`).
  final String address;

  /// City name (`city`).
  final String city;

  /// Country display name (`country_trans`).
  final String country;

  /// Two-letter lowercase ISO country code (`countrycode` / `cc1`).
  final String countryCode;

  /// Ordered unique gallery image URLs extracted from room photos & preview.
  final List<String> photoUrls;

  /// Normalized `0–5 ★` rating (carried from preview card when absent from details).
  final double ratingOutOfFive;

  /// Raw `0–10` review score.
  final double rawReviewScore;

  /// Qualitative score descriptor (`Superb`, `Fabulous`, etc.).
  final String reviewScoreWord;

  /// Total guest review count (`review_nr`).
  final int reviewCount;

  /// Nightly rate (`gross_amount_per_night.value` or `totalPrice / nights`).
  final double nightlyPrice;

  /// Total gross stay price (`gross_amount.value`).
  final double totalPrice;

  /// Currency code of [nightlyPrice] and [totalPrice].
  final String currencyCode;

  /// Number of nights covered by [totalPrice].
  final int nights;

  /// Remaining rooms reported by Booking.com (`available_rooms`).
  final int availableRooms;

  /// Whether Booking.com marks the property sold out (`soldout == 1`).
  final bool isSoldOut;

  /// Whether a Booking.com Genius discount applies (`is_genius_deal == 1`).
  final bool isGeniusDeal;

  /// Distance from city center in kilometers (`distance_to_cc`).
  final double? distanceToCenterKm;

  /// Property latitude for future map view.
  final double? latitude;

  /// Property longitude for future map view.
  final double? longitude;

  /// Optional excluded taxes/charges amount (`excluded_amount.value`).
  final double? excludedChargesAmount;

  /// Currency code of [excludedChargesAmount] (`excluded_amount.currency`).
  final String? excludedChargesCurrency;

  /// Deduplicated property highlights & amenities (`property_highlight_strip`,
  /// `top_ufi_benefits`, and `facilities_block.facilities`).
  final List<String> amenities;

  /// Important check-in/policy notes (`hotel_important_information_with_codes`).
  final List<String> importantInfo;

  /// Room options and cancellation policies (`rooms` + `block`).
  final List<StayRoomOption> rooms;

  /// Formatted `"Address, City, Country"` display string.
  String get fullAddress {
    final List<String> parts = <String>[
      address.trim(),
      city.trim(),
      country.trim(),
    ].where((String p) => p.isNotEmpty).toList(growable: false);
    final List<String> unique = <String>[];
    for (final String part in parts) {
      if (!unique.any((String e) => e.toLowerCase() == part.toLowerCase())) {
        unique.add(part);
      }
    }
    return unique.join(', ');
  }

  /// Whether an overall `0–5 ★` rating is available.
  bool get hasRating => ratingOutOfFive > 0.0;

  /// Converts this detail snapshot into a [StayListing] so wishlist heart
  /// bookmarking (`SavedStaysCubit`) works even when opened via deep link.
  StayListing toStayListing() {
    return StayListing(
      id: hotelId,
      name: name,
      city: city,
      country: country,
      countryCode: countryCode,
      coverPhotoUrl: photoUrls.isNotEmpty ? photoUrls.first : '',
      photoUrls: photoUrls,
      ratingOutOfFive: ratingOutOfFive,
      rawReviewScore: rawReviewScore,
      reviewScoreWord: reviewScoreWord,
      reviewCount: reviewCount,
      nightlyPrice: nightlyPrice,
      totalPrice: totalPrice,
      currencyCode: currencyCode,
      nights: nights,
      propertyClass: 0,
      category: category,
      latitude: latitude,
      longitude: longitude,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        hotelId,
        name,
        category,
        address,
        city,
        country,
        countryCode,
        photoUrls,
        ratingOutOfFive,
        rawReviewScore,
        reviewScoreWord,
        reviewCount,
        nightlyPrice,
        totalPrice,
        currencyCode,
        nights,
        availableRooms,
        isSoldOut,
        isGeniusDeal,
        distanceToCenterKm,
        latitude,
        longitude,
        excludedChargesAmount,
        excludedChargesCurrency,
        amenities,
        importantInfo,
        rooms,
      ];
}

/// Room rate & policy summary extracted from `getHotelDetails` `rooms` + `block`.
final class StayRoomOption extends Equatable {
  /// Creates an immutable [StayRoomOption].
  const StayRoomOption({
    required this.roomId,
    required this.name,
    required this.description,
    required this.isRefundable,
    this.maxOccupancy = 2,
    this.roomSizeM2 = 0,
    this.bedSummary = '',
    this.cancellationTitle = '',
    this.cancellationDescription = '',
  });

  /// Booking.com room identifier.
  final String roomId;

  /// Room offer title (`block.name` or `block.room_name`).
  final String name;

  /// Detailed room description (`rooms[id].description`).
  final String description;

  /// Whether free cancellation applies (`block.refundable == 1`).
  final bool isRefundable;

  /// Maximum guests permitted (`block.max_occupancy`).
  final int maxOccupancy;

  /// Room surface area in square meters (`block.room_surface_in_m2`).
  final int roomSizeM2;

  /// Formatted bed configuration summary (`rooms[id].bed_configurations`).
  final String bedSummary;

  /// Short cancellation status label (`Free cancellation`).
  final String cancellationTitle;

  /// Full cancellation deadline copy (`paymentterms.cancellation.description`).
  final String cancellationDescription;

  @override
  List<Object?> get props => <Object?>[
        roomId,
        name,
        description,
        isRefundable,
        maxOccupancy,
        roomSizeM2,
        bedSummary,
        cancellationTitle,
        cancellationDescription,
      ];
}
