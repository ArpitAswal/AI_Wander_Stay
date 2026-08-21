import '../../domain/entities/hotel_destination_entity.dart';

/// Booking.com destination match returned by the searchDestination endpoint.
///
/// The API can return multiple destinations for a single query, so we keep the
/// structure narrow and only extract the fields needed for the hotel search.
class HotelDestinationDTO {
  final List<HotelDestinationDataDTO> data;
  final String message;
  final bool status;
  final int timestamp;

  const HotelDestinationDTO({
    required this.data,
    required this.message,
    required this.status,
    required this.timestamp,
  });

  factory HotelDestinationDTO.fromJson(Map<String, dynamic> json) {
    final list = json['data'] as List<dynamic>? ?? [];
    return HotelDestinationDTO(
      data: list
          .map((item) => HotelDestinationDataDTO.fromJson(
              Map<String, dynamic>.from(item as Map)))
          .toList(),
      message: json['message']?.toString() ?? '',
      status: json['status'] ?? false,
      timestamp: (json['timestamp'] as num?)?.toInt() ?? 0,
    );
  }

  HotelDestinationEntity toEntity() {
    return HotelDestinationEntity(
      apiMessage: message,
      apiStatus: status,
      apiTimestamp: timestamp,
      destinations: data.map((item) => item.toEntity()).toList(),
    );
  }
}

class HotelDestinationDataDTO {
  final String cc1;
  final String cityName;
  final int cityUfi;
  final String country;
  final String destId;
  final String destType;
  final int hotels;
  final String? imageUrl;
  final String label;
  final double latitude;
  final String lc;
  final double longitude;
  final String name;
  final int nrHotels;
  final String region;
  final String roundtrip;
  final String searchType;
  final String type;

  const HotelDestinationDataDTO({
    required this.cc1,
    required this.cityName,
    required this.cityUfi,
    required this.country,
    required this.destId,
    required this.destType,
    required this.hotels,
    this.imageUrl,
    required this.label,
    required this.latitude,
    required this.lc,
    required this.longitude,
    required this.name,
    required this.nrHotels,
    required this.region,
    required this.roundtrip,
    required this.searchType,
    required this.type,
  });

  factory HotelDestinationDataDTO.fromJson(Map<String, dynamic> json) {
    return HotelDestinationDataDTO(
      cc1: json['cc1']?.toString() ?? '',
      cityName: json['city_name']?.toString() ?? '',
      cityUfi: (json['city_ufi'] as num?)?.toInt() ?? 0,
      country: json['country']?.toString() ?? '',
      destId: json['dest_id']?.toString() ?? '',
      destType: json['dest_type']?.toString() ?? '',
      hotels: (json['hotels'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url']?.toString(),
      label: json['label']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      lc: json['lc']?.toString() ?? '',
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      name: json['name']?.toString() ?? '',
      nrHotels: (json['nr_hotels'] as num?)?.toInt() ?? 0,
      region: json['region']?.toString() ?? '',
      roundtrip: json['roundtrip']?.toString() ?? '',
      searchType: json['search_type']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
    );
  }

  HotelDestinationItemEntity toEntity() {
    return HotelDestinationItemEntity(
      cityName: cityName,
      countryCode: cc1,
      countryName: country,
      destinationId: destId,
      destinationName: name,
      destinationType: destType,
      formattedAddress: label,
      hotelCount: hotels,
      imageUrl: imageUrl,
      languageCode: lc,
      latitude: latitude,
      locationType: type,
      longitude: longitude,
      nearbyHotelsCount: nrHotels,
      regionName: region,
      roundTripToken: roundtrip,
      searchType: searchType,
      uniqueCityId: cityUfi,
    );
  }
}
