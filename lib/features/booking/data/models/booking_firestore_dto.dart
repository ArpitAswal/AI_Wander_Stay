import 'package:wanderstay/core/network/dto/base_dto.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';

/// Defensive DTO serializing [BookingRecord] to/from Cloud Firestore
/// (`WanderStay/data/users/{uid}/bookings/{bookingId}`) and local pending queue
/// payloads.
///
/// Only masked Booking Profile metadata is ever serialized (`govtIdMasked`);
/// raw Government IDs and PINs are never persisted in booking documents.
final class BookingFirestoreDto implements BaseDto {
  /// Creates a [BookingFirestoreDto].
  const BookingFirestoreDto({
    required this.id,
    required this.uid,
    required this.attemptId,
    required this.stayId,
    required this.stayName,
    required this.coverPhotoUrl,
    required this.city,
    required this.country,
    required this.roomName,
    required this.bedSummary,
    required this.policyText,
    required this.arrivalDate,
    required this.departureDate,
    required this.nights,
    required this.roomQty,
    required this.adults,
    required this.subtotalAmount,
    required this.taxesAmount,
    required this.totalAmount,
    required this.currencyCode,
    required this.status,
    required this.createdAtMs,
    required this.checkinProfileId,
    required this.guestName,
    required this.guestEmail,
    required this.guestPhone,
    required this.govtIdMasked,
    this.paymentMethod = '',
    this.paymentId = '',
    this.orderId = '',
    required this.isForeignVisitor,
  });

  /// Converts domain [BookingRecord] into a serializable DTO.
  factory BookingFirestoreDto.fromDomain(BookingRecord record) {
    return BookingFirestoreDto(
      id: record.id,
      uid: record.uid,
      attemptId: record.attemptId,
      stayId: record.stayId,
      stayName: record.stayName,
      coverPhotoUrl: record.coverPhotoUrl,
      city: record.city,
      country: record.country,
      roomName: record.roomName,
      bedSummary: record.bedSummary,
      policyText: record.policyText,
      arrivalDate: record.arrivalDate,
      departureDate: record.departureDate,
      nights: record.nights,
      roomQty: record.roomQty,
      adults: record.adults,
      subtotalAmount: record.subtotalAmount,
      taxesAmount: record.taxesAmount,
      totalAmount: record.totalAmount,
      currencyCode: record.currencyCode,
      status: record.status.name,
      createdAtMs: record.createdAtMs,
      checkinProfileId: record.checkinProfileId,
      guestName: record.guestName,
      guestEmail: record.guestEmail,
      guestPhone: record.guestPhone,
      govtIdMasked: record.govtIdMasked,
      paymentMethod: record.paymentMethod,
      paymentId: record.paymentId,
      orderId: record.orderId,
      isForeignVisitor: record.isForeignVisitor,
    );
  }

  /// Defensively parses a Firestore or pending-JSON booking payload.
  factory BookingFirestoreDto.fromJson(
    Map<String, dynamic> json, {
    String? fallbackId,
  }) {
    final String parsedId = _readString(json['id']);
    return BookingFirestoreDto(
      id: parsedId.isNotEmpty ? parsedId : (fallbackId?.trim() ?? ''),
      uid: _readString(json['uid']),
      attemptId: _readString(json['attemptId']),
      stayId: _readString(json['stayId']),
      stayName: _readString(json['stayName']),
      coverPhotoUrl: _readString(json['coverPhotoUrl']),
      city: _readString(json['city']),
      country: _readString(json['country']),
      roomName: _readString(json['roomName']),
      bedSummary: _readString(json['bedSummary']),
      policyText: _readString(json['policyText']),
      arrivalDate: _readString(json['arrivalDate']),
      departureDate: _readString(json['departureDate']),
      nights: _readInt(json['nights'], fallback: 1),
      roomQty: _readInt(json['roomQty'], fallback: 1),
      adults: _readInt(json['adults'], fallback: 1),
      subtotalAmount: _readDouble(json['subtotalAmount']),
      taxesAmount: _readDouble(json['taxesAmount']),
      totalAmount: _readDouble(json['totalAmount']),
      currencyCode: _readString(json['currencyCode'], fallback: 'USD'),
      status: _readString(json['status'], fallback: 'confirmed'),
      createdAtMs: _readInt(json['createdAtMs']),
      checkinProfileId: _readString(json['checkinProfileId']),
      guestName: _readString(json['guestName']),
      guestEmail: _readString(json['guestEmail']),
      guestPhone: _readString(json['guestPhone']),
      govtIdMasked: _readString(json['govtIdMasked']),
      paymentMethod: _readString(json['paymentMethod']),
      paymentId: _readString(json['paymentId']),
      orderId: _readString(json['orderId']),
      isForeignVisitor: json['isForeignVisitor'] == true,
    );
  }

  /// Booking document ID.
  final String id;

  /// Owner Firebase Auth UID.
  final String uid;

  /// Idempotency payment attempt ID.
  final String attemptId;

  /// Stay `hotel_id`.
  final String stayId;

  /// Stay name snapshot.
  final String stayName;

  /// Stay cover photo URL snapshot.
  final String coverPhotoUrl;

  /// Stay city snapshot.
  final String city;

  /// Stay country snapshot.
  final String country;

  /// Room name snapshot.
  final String roomName;

  /// Bed configuration summary snapshot.
  final String bedSummary;

  /// Policy summary snapshot.
  final String policyText;

  /// Arrival ISO date.
  final String arrivalDate;

  /// Departure ISO date.
  final String departureDate;

  /// Nights count.
  final int nights;

  /// Booked rooms count.
  final int roomQty;

  /// Adult count.
  final int adults;

  /// Room subtotal.
  final double subtotalAmount;

  /// Taxes & charges.
  final double taxesAmount;

  /// Grand total paid.
  final double totalAmount;

  /// ISO currency code.
  final String currencyCode;

  /// Serialized booking status (`confirmed`).
  final String status;

  /// Confirmation UTC epoch ms.
  final int createdAtMs;

  /// Referenced Booking Profile ID.
  final String checkinProfileId;

  /// Guest full name snapshot.
  final String guestName;

  /// Guest email snapshot.
  final String guestEmail;

  /// Guest phone snapshot.
  final String guestPhone;

  /// Masked Govt ID snapshot.
  final String govtIdMasked;

  /// Razorpay payment method label snapshot.
  final String paymentMethod;

  /// Razorpay payment ID (`pay_...`), when available.
  final String paymentId;

  /// Razorpay order ID (`order_...`), when available.
  final String orderId;

  /// Visitor declaration flag.
  final bool isForeignVisitor;

  @override
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'uid': uid,
      'attemptId': attemptId,
      'stayId': stayId,
      'stayName': stayName,
      'coverPhotoUrl': coverPhotoUrl,
      'city': city,
      'country': country,
      'roomName': roomName,
      'bedSummary': bedSummary,
      'policyText': policyText,
      'arrivalDate': arrivalDate,
      'departureDate': departureDate,
      'nights': nights,
      'roomQty': roomQty,
      'adults': adults,
      'subtotalAmount': subtotalAmount,
      'taxesAmount': taxesAmount,
      'totalAmount': totalAmount,
      'currencyCode': currencyCode,
      'status': status,
      'createdAtMs': createdAtMs,
      'checkinProfileId': checkinProfileId,
      'guestName': guestName,
      'guestEmail': guestEmail,
      'guestPhone': guestPhone,
      'govtIdMasked': govtIdMasked,
      'paymentMethod': paymentMethod,
      'paymentId': paymentId,
      'orderId': orderId,
      'isForeignVisitor': isForeignVisitor,
    };
  }

  /// Converts DTO into domain [BookingRecord], or `null` if identifiers are
  /// missing or invalid.
  BookingRecord? toDomainOrNull({bool isPendingSync = false}) {
    if (id.isEmpty || stayId.isEmpty || stayName.isEmpty) {
      return null;
    }
    return BookingRecord(
      id: id,
      uid: uid,
      attemptId: attemptId,
      stayId: stayId,
      stayName: stayName,
      coverPhotoUrl: coverPhotoUrl,
      city: city,
      country: country,
      roomName: roomName,
      bedSummary: bedSummary,
      policyText: policyText,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
      nights: nights < 1 ? 1 : nights,
      roomQty: roomQty < 1 ? 1 : roomQty,
      adults: adults < 1 ? 1 : adults,
      subtotalAmount: subtotalAmount,
      taxesAmount: taxesAmount,
      totalAmount: totalAmount,
      currencyCode: currencyCode.isEmpty ? 'USD' : currencyCode,
      status: BookingStatus.confirmed,
      createdAtMs: createdAtMs,
      checkinProfileId: checkinProfileId,
      guestName: guestName,
      guestEmail: guestEmail,
      guestPhone: guestPhone,
      govtIdMasked: govtIdMasked,
      paymentMethod: paymentMethod,
      paymentId: paymentId,
      orderId: orderId,
      isForeignVisitor: isForeignVisitor,
      isPendingSync: isPendingSync,
    );
  }

  static String _readString(Object? value, {String fallback = ''}) {
    if (value is String) {
      final String trimmed = value.trim();
      return trimmed.isNotEmpty ? trimmed : fallback;
    }
    return fallback;
  }

  static int _readInt(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return fallback;
  }

  static double _readDouble(Object? value) {
    if (value is num) return value.toDouble();
    return 0.0;
  }
}
