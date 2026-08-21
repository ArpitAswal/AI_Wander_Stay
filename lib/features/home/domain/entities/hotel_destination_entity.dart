import 'package:equatable/equatable.dart';

class HotelDestinationItemEntity extends Equatable {
  final String cityName;
  final String countryCode;
  final String countryName;
  final String destinationId;
  final String destinationName;
  final String destinationType;
  final String formattedAddress;
  final int hotelCount;
  final String? imageUrl;
  final String languageCode;
  final double latitude;
  final String locationType;
  final double longitude;
  final int nearbyHotelsCount;
  final String regionName;
  final String roundTripToken;
  final String searchType;
  final int uniqueCityId;

  const HotelDestinationItemEntity({
    required this.cityName,
    required this.countryCode,
    required this.countryName,
    required this.destinationId,
    required this.destinationName,
    required this.destinationType,
    required this.formattedAddress,
    required this.hotelCount,
    this.imageUrl,
    required this.languageCode,
    required this.latitude,
    required this.locationType,
    required this.longitude,
    required this.nearbyHotelsCount,
    required this.regionName,
    required this.roundTripToken,
    required this.searchType,
    required this.uniqueCityId,
  });

  @override
  List<Object?> get props => [
        cityName,
        countryCode,
        countryName,
        destinationId,
        destinationName,
        destinationType,
        formattedAddress,
        hotelCount,
        imageUrl,
        languageCode,
        latitude,
        locationType,
        longitude,
        nearbyHotelsCount,
        regionName,
        roundTripToken,
        searchType,
        uniqueCityId,
      ];
}

class HotelDestinationEntity extends Equatable {
  final String apiMessage;
  final bool apiStatus;
  final int apiTimestamp;
  final List<HotelDestinationItemEntity> destinations;

  const HotelDestinationEntity({
    required this.apiMessage,
    required this.apiStatus,
    required this.apiTimestamp,
    required this.destinations,
  });

  @override
  List<Object?> get props => [
        apiMessage,
        apiStatus,
        apiTimestamp,
        destinations,
      ];
}
