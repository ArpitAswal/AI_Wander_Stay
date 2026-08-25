import 'package:equatable/equatable.dart';

class HotelSearchItemEntity extends Equatable {
  final String hotelId;
  final String name;
  final String accessibilityLabel;
  final double price;
  final double? strikethroughPrice;
  final String currency;
  final double rating;
  final int reviewCount;
  final String reviewScoreWord;
  final String? imageUrl;
  final List<String> photoUrls;
  final double latitude;
  final double longitude;
  final String cityName;
  final String countryCode;
  final String checkinFrom;
  final String checkinUntil;
  final String checkinDate;
  final String checkoutFrom;
  final String checkoutUntil;
  final String checkoutDate;
  final int accuratePropertyClass;
  final int propertyClass;
  final int qualityClass;
  final int rankingPosition;
  final int position;
  final bool isPreferred;
  final int ufi;
  final List<String> blockIds;
  final int mainPhotoId;

  const HotelSearchItemEntity({
    required this.hotelId,
    required this.name,
    required this.accessibilityLabel,
    required this.price,
    this.strikethroughPrice,
    required this.currency,
    required this.rating,
    required this.reviewCount,
    required this.reviewScoreWord,
    this.imageUrl,
    required this.photoUrls,
    required this.latitude,
    required this.longitude,
    required this.cityName,
    required this.countryCode,
    required this.checkinFrom,
    required this.checkinUntil,
    required this.checkinDate,
    required this.checkoutFrom,
    required this.checkoutUntil,
    required this.checkoutDate,
    required this.accuratePropertyClass,
    required this.propertyClass,
    required this.qualityClass,
    required this.rankingPosition,
    required this.position,
    required this.isPreferred,
    required this.ufi,
    required this.blockIds,
    required this.mainPhotoId,
  });

  @override
  List<Object?> get props => [
        hotelId,
        name,
        accessibilityLabel,
        price,
        strikethroughPrice,
        currency,
        rating,
        reviewCount,
        reviewScoreWord,
        imageUrl,
        photoUrls,
        latitude,
        longitude,
        cityName,
        countryCode,
        checkinFrom,
        checkinUntil,
        checkinDate,
        checkoutFrom,
        checkoutUntil,
        checkoutDate,
        accuratePropertyClass,
        propertyClass,
        qualityClass,
        rankingPosition,
        position,
        isPreferred,
        ufi,
        blockIds,
        mainPhotoId,
      ];
}

class BookingHotelEntity extends Equatable {
  final String apiMessage;
  final bool apiStatus;
  final int apiTimestamp;
  final List<HotelSearchItemEntity> hotels;
  final String totalProperties;

  const BookingHotelEntity({
    required this.apiMessage,
    required this.apiStatus,
    required this.apiTimestamp,
    required this.hotels,
    required this.totalProperties,
  });

  @override
  List<Object?> get props => [
        apiMessage,
        apiStatus,
        apiTimestamp,
        hotels,
        totalProperties,
      ];
}
