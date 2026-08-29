import '../../domain/entities/hotel_search_entity.dart';

class HotelSearchResponseDTO {
  final bool status;
  final String message;
  final int timestamp;
  final BookingHotelSearchDataDTO? data;

  const HotelSearchResponseDTO({
    required this.status,
    required this.message,
    required this.timestamp,
    this.data,
  });

  factory HotelSearchResponseDTO.fromJson(Map<String, dynamic> json) {
    return HotelSearchResponseDTO(
      status: json['status'] ?? false,
      message: json['message']?.toString() ?? '',
      timestamp: (json['timestamp'] as num?)?.toInt() ?? 0,
      data: json['data'] != null
          ? BookingHotelSearchDataDTO.fromJson(
              Map<String, dynamic>.from(json['data'] as Map),
            )
          : null,
    );
  }

  BookingHotelEntity toEntity() {
    final metaList = data?.meta ?? [];
    String totalProps = '';
    if (metaList.isNotEmpty) {
      final firstMeta = metaList.first;
      if (firstMeta is Map) {
        totalProps = firstMeta['title']?.toString() ?? '';
      }
    }

    return BookingHotelEntity(
      apiMessage: message,
      apiStatus: status,
      apiTimestamp: timestamp,
      hotels: data?.hotels.map((h) => h.toEntity()).toList() ?? [],
      totalProperties: totalProps,
    );
  }
}

class BookingHotelSearchDataDTO {
  final List<BookingHotelSearchItemDTO> hotels;
  final List<dynamic> meta;

  const BookingHotelSearchDataDTO({required this.hotels, required this.meta});

  factory BookingHotelSearchDataDTO.fromJson(Map<String, dynamic> json) {
    final hotelsList = json['hotels'] as List<dynamic>? ?? [];
    final metaList = json['meta'] as List<dynamic>? ?? [];
    return BookingHotelSearchDataDTO(
      hotels: hotelsList
          .map(
            (h) => BookingHotelSearchItemDTO.fromJson(
              Map<String, dynamic>.from(h as Map),
            ),
          )
          .toList(),
      meta: metaList,
    );
  }
}

class BookingHotelSearchItemDTO {
  final String accessibilityLabel;
  final BookingHotelPropertyDTO? property;

  const BookingHotelSearchItemDTO({
    required this.accessibilityLabel,
    this.property,
  });

  factory BookingHotelSearchItemDTO.fromJson(Map<String, dynamic> json) {
    return BookingHotelSearchItemDTO(
      accessibilityLabel: _cleanAccessibilityLabel(
        json['accessibilityLabel']?.toString(),
      ),
      property: json['property'] != null
          ? BookingHotelPropertyDTO.fromJson(
              Map<String, dynamic>.from(json['property'] as Map),
            )
          : null,
    );
  }

  static String _cleanAccessibilityLabel(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    return raw
        .replaceAll(r'\n', '\n')
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .join(' • ')
        .replaceAll(RegExp(r'\.{2,}'), '.')
        .replaceAll(RegExp(r'\s*•\s*'), ' • ')
        .trim();
  }

  HotelSearchItemEntity toEntity() {
    return HotelSearchItemEntity(
      hotelId: property?.id.toString() ?? '',
      name: property?.name ?? '',
      accessibilityLabel: accessibilityLabel,
      price: property?.priceBreakdown?.grossPrice?.value ?? 0.0,
      strikethroughPrice: property?.priceBreakdown?.strikethroughPrice?.value,
      currency: property?.priceBreakdown?.grossPrice?.currency ?? 'USD',
      rating: property?.reviewScore ?? 0.0,
      reviewCount: property?.reviewCount ?? 0,
      reviewScoreWord: property?.reviewScoreWord ?? '',
      imageUrl: property?.photoUrls.isNotEmpty == true
          ? property!.photoUrls.first
          : null,
      photoUrls: property?.photoUrls ?? [],
      latitude: property?.latitude ?? 0.0,
      longitude: property?.longitude ?? 0.0,
      cityName: property?.wishlistName ?? '',
      countryCode: property?.countryCode ?? '',
      checkinFrom: property?.checkin?.fromTime ?? '',
      checkinUntil: property?.checkin?.untilTime ?? '',
      checkinDate: property?.checkinDate ?? '',
      checkoutFrom: property?.checkout?.fromTime ?? '',
      checkoutUntil: property?.checkout?.untilTime ?? '',
      checkoutDate: property?.checkoutDate ?? '',
      accuratePropertyClass: property?.accuratePropertyClass ?? 0,
      propertyClass: property?.propertyClass ?? 0,
      qualityClass: property?.qualityClass ?? 0,
      rankingPosition: property?.rankingPosition ?? 0,
      position: property?.position ?? 0,
      isPreferred: property?.isPreferred ?? false,
      ufi: property?.ufi ?? 0,
      blockIds: property?.blockIds ?? [],
      mainPhotoId: property?.mainPhotoId ?? 0,
    );
  }
}

class BookingHotelPropertyDTO {
  final int id;
  final String name;
  final double reviewScore;
  final int reviewCount;
  final String reviewScoreWord;
  final List<String> photoUrls;
  final double latitude;
  final double longitude;
  final String wishlistName;
  final String countryCode;
  final int accuratePropertyClass;
  final int propertyClass;
  final int qualityClass;
  final int rankingPosition;
  final int position;
  final bool isPreferred;
  final int ufi;
  final List<String> blockIds;
  final int mainPhotoId;
  final String checkinDate;
  final String checkoutDate;
  final BookingTimeWindowDTO? checkin;
  final BookingTimeWindowDTO? checkout;
  final BookingPriceBreakdownDTO? priceBreakdown;

  const BookingHotelPropertyDTO({
    required this.id,
    required this.name,
    required this.reviewScore,
    required this.reviewCount,
    required this.reviewScoreWord,
    required this.photoUrls,
    required this.latitude,
    required this.longitude,
    required this.wishlistName,
    required this.countryCode,
    required this.accuratePropertyClass,
    required this.propertyClass,
    required this.qualityClass,
    required this.rankingPosition,
    required this.position,
    required this.isPreferred,
    required this.ufi,
    required this.blockIds,
    required this.mainPhotoId,
    required this.checkinDate,
    required this.checkoutDate,
    this.checkin,
    this.checkout,
    this.priceBreakdown,
  });

  factory BookingHotelPropertyDTO.fromJson(Map<String, dynamic> json) {
    final photos = json['photoUrls'] as List<dynamic>? ?? [];
    final blocks = json['blockIds'] as List<dynamic>? ?? [];
    return BookingHotelPropertyDTO(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      reviewScore: (json['reviewScore'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      reviewScoreWord: json['reviewScoreWord']?.toString() ?? '',
      photoUrls: photos.map((p) => p.toString()).toList(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      wishlistName: json['wishlistName']?.toString() ?? '',
      countryCode: json['countryCode']?.toString() ?? '',
      accuratePropertyClass:
          (json['accuratePropertyClass'] as num?)?.toInt() ?? 0,
      propertyClass: (json['propertyClass'] as num?)?.toInt() ?? 0,
      qualityClass: (json['qualityClass'] as num?)?.toInt() ?? 0,
      rankingPosition: (json['rankingPosition'] as num?)?.toInt() ?? 0,
      position: (json['position'] as num?)?.toInt() ?? 0,
      isPreferred: json['isPreferred'] == true,
      ufi: (json['ufi'] as num?)?.toInt() ?? 0,
      blockIds: blocks.map((b) => b.toString()).toList(),
      mainPhotoId: (json['mainPhotoId'] as num?)?.toInt() ?? 0,
      checkinDate: json['checkinDate']?.toString() ?? '',
      checkoutDate: json['checkoutDate']?.toString() ?? '',
      checkin: json['checkin'] != null
          ? BookingTimeWindowDTO.fromJson(
              Map<String, dynamic>.from(json['checkin'] as Map),
            )
          : null,
      checkout: json['checkout'] != null
          ? BookingTimeWindowDTO.fromJson(
              Map<String, dynamic>.from(json['checkout'] as Map),
            )
          : null,
      priceBreakdown: json['priceBreakdown'] != null
          ? BookingPriceBreakdownDTO.fromJson(
              Map<String, dynamic>.from(json['priceBreakdown'] as Map),
            )
          : null,
    );
  }
}

class BookingTimeWindowDTO {
  final String fromTime;
  final String untilTime;

  const BookingTimeWindowDTO({required this.fromTime, required this.untilTime});

  factory BookingTimeWindowDTO.fromJson(Map<String, dynamic> json) {
    return BookingTimeWindowDTO(
      fromTime: json['fromTime']?.toString() ?? '',
      untilTime: json['untilTime']?.toString() ?? '',
    );
  }
}

class BookingPriceBreakdownDTO {
  final BookingGrossPriceDTO? grossPrice;
  final BookingGrossPriceDTO? strikethroughPrice;
  final List<String> benefitBadges;

  const BookingPriceBreakdownDTO({
    this.grossPrice,
    this.strikethroughPrice,
    this.benefitBadges = const [],
  });

  factory BookingPriceBreakdownDTO.fromJson(Map<String, dynamic> json) {
    final badges = json['benefitBadges'] as List<dynamic>? ?? [];
    return BookingPriceBreakdownDTO(
      grossPrice: json['grossPrice'] != null
          ? BookingGrossPriceDTO.fromJson(
              Map<String, dynamic>.from(json['grossPrice'] as Map),
            )
          : null,
      strikethroughPrice: json['strikethroughPrice'] != null
          ? BookingGrossPriceDTO.fromJson(
              Map<String, dynamic>.from(json['strikethroughPrice'] as Map),
            )
          : null,
      benefitBadges: badges.map((b) => b.toString()).toList(),
    );
  }
}

class BookingGrossPriceDTO {
  final String currency;
  final double value;

  const BookingGrossPriceDTO({required this.currency, required this.value});

  factory BookingGrossPriceDTO.fromJson(Map<String, dynamic> json) {
    return BookingGrossPriceDTO(
      currency: json['currency']?.toString() ?? 'USD',
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
