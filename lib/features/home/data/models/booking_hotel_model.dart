/// Booking.com hotel result returned by the searchHotels endpoint.
///
/// The response shape can vary slightly across bookings and partners, so the
/// parser defensively checks multiple candidate keys before falling back.
class BookingHotelOfferDTO {
  final String hotelId;
  final String hotelName;
  final String price;
  final String currency;
  final double? rating;
  final String? imageUrl;

  const BookingHotelOfferDTO({
    required this.hotelId,
    required this.hotelName,
    required this.price,
    required this.currency,
    required this.rating,
    required this.imageUrl,
  });

  factory BookingHotelOfferDTO.fromJson(Map<String, dynamic> json) {
    final property = _asMap(json['property']);
    final priceBreakdown = _asMap(json['priceBreakdown']);
    final grossPrice = _asMap(priceBreakdown['grossPrice']);

    return BookingHotelOfferDTO(
      hotelId: '${json['hotel_id'] ?? json['hotelId'] ?? ''}',
      hotelName: _firstString([
            property['name'],
            property['wishlistName'],
            json['hotel_name'],
          ]) ??
          'Unknown stay',
      price: _firstString([
            grossPrice['value'],
            priceBreakdown['grossPriceValue'],
            json['price'],
          ]) ??
          '0',
      currency: _firstString([
            grossPrice['currency'],
            priceBreakdown['currency'],
            json['currency_code'],
          ]) ??
          'USD',
      rating: _firstDouble([
        property['reviewScore'],
        property['review_score'],
        json['reviewScore'],
      ]),
      imageUrl: _firstString([
        property['photoUrl'],
        property['photo_url'],
        property['mainPhotoUrl'],
        property['main_photo_url'],
        json['image_url'],
        json['photo_url'],
      ]),
    );
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    return const <String, dynamic>{};
  }

  static String? _firstString(List<dynamic> candidates) {
    for (final candidate in candidates) {
      final text = candidate?.toString().trim();
      if (text != null && text.isNotEmpty && text != 'null') {
        return text;
      }
    }
    return null;
  }

  static double? _firstDouble(List<dynamic> candidates) {
    for (final candidate in candidates) {
      if (candidate is num) return candidate.toDouble();
      final text = candidate?.toString().trim();
      if (text != null && text.isNotEmpty && text != 'null') {
        final parsed = double.tryParse(text);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }
}
