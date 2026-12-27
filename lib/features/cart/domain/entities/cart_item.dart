import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';

/// Immutable domain entity representing a stay added to the user's cart
/// along with selected trip dates, guests, room quantity, room/policy snapshot,
/// and snapshot pricing.
///
/// Keyed in Firestore at `users/{uid}/cart/{hotelId}` so `CartScreen` renders
/// offline/cached items with zero RapidAPI calls while Checkout re-validates
/// live availability and rates before payment.
final class CartItem extends Equatable {
  /// Creates an immutable [CartItem].
  const CartItem({
    required this.listing,
    required this.arrivalDate,
    required this.departureDate,
    required this.nights,
    required this.adults,
    required this.roomQty,
    required this.nightlyPrice,
    required this.totalPrice,
    required this.addedAtMs,
    this.cartDocId,
    this.availableRooms,
    this.excludedChargesAmount,
    this.roomName = '',
    this.bedSummary = '',
    this.maxOccupancyPerRoom = 2,
    this.cancellationSummary = '',
    this.policyNotes = const <String>[],
    int? updatedAtMs,
  }) : updatedAtMs = updatedAtMs ?? addedAtMs;

  /// Builds a [CartItem] snapshot from full [StayDetails] and active trip
  /// selections, scaling excluded charges proportionally by [nights].
  factory CartItem.fromStayDetails({
    required StayDetails details,
    required DateTime arrivalDate,
    required DateTime departureDate,
    required int nights,
    int adults = 1,
    int roomQty = 1,
    int? timestampMs,
  }) {
    final int nowMs =
        timestampMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    final int safeNights = nights < 1 ? 1 : nights;
    final StayRoomOption? primaryRoom =
        details.rooms.isNotEmpty ? details.rooms.first : null;
    final String cancelSummary = primaryRoom != null &&
            primaryRoom.cancellationDescription.trim().isNotEmpty
        ? primaryRoom.cancellationDescription.trim()
        : (primaryRoom?.cancellationTitle.trim() ?? '');

    final List<String> policies = <String>[
      if (cancelSummary.isNotEmpty) cancelSummary,
      ...details.importantInfo.where(
        (String info) => info.trim().isNotEmpty && info.trim() != cancelSummary,
      ),
    ];

    final int baseNights = details.nights < 1 ? 1 : details.nights;
    final int rawMaxOccupancy = primaryRoom?.maxOccupancy ?? 2;
    final double? scaledExcluded = details.excludedChargesAmount != null &&
            details.excludedChargesAmount! > 0
        ? (details.excludedChargesAmount! / baseNights) * safeNights
        : null;

    return CartItem(
      listing: details.toStayListing(),
      arrivalDate: _formatIsoDate(arrivalDate),
      departureDate: _formatIsoDate(departureDate),
      nights: safeNights,
      adults: adults < 1 ? 1 : adults,
      roomQty: roomQty < 1 ? 1 : roomQty,
      availableRooms:
          details.availableRooms > 0 ? details.availableRooms : null,
      nightlyPrice: details.nightlyPrice,
      totalPrice: details.totalPrice,
      excludedChargesAmount: scaledExcluded,
      roomName: primaryRoom?.name ?? '',
      bedSummary: primaryRoom?.bedSummary ?? '',
      maxOccupancyPerRoom: rawMaxOccupancy < 1 ? 2 : rawMaxOccupancy,
      cancellationSummary: cancelSummary,
      policyNotes: List<String>.unmodifiable(policies),
      addedAtMs: nowMs,
      updatedAtMs: nowMs,
    );
  }

  static String _formatIsoDate(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Builds the canonical composite Firestore cart key (`hotelId_arrival_departure`)
  /// so identical stays with different dates coexist as separate cart entries.
  static String buildCartItemId({
    required String hotelId,
    required String arrivalDate,
    required String departureDate,
  }) =>
      '${hotelId.trim()}_${arrivalDate.trim()}_${departureDate.trim()}';

  /// Optional explicit Firestore document ID (preserved for legacy `hotelId` docs).
  final String? cartDocId;

  /// Cached hotel summary (`id`, `name`, `city`, `country`, cover photo, rating).
  final StayListing listing;

  /// Selected check-in date in ISO `YYYY-MM-DD` format.
  final String arrivalDate;

  /// Selected check-out date in ISO `YYYY-MM-DD` format.
  final String departureDate;

  /// Number of nights covered by [totalPrice] (`>= 1`).
  final int nights;

  /// Number of adult guests (`>= 1`).
  final int adults;

  /// Selected room count (`>= 1`).
  final int roomQty;

  /// Remaining available rooms snapshot when known (`null` if unknown).
  final int? availableRooms;

  /// Per-room nightly rate in [currencyCode].
  final double nightlyPrice;

  /// Per-room stay gross subtotal across [nights] in [currencyCode].
  final double totalPrice;

  /// Optional per-room excluded taxes/charges across [nights].
  final double? excludedChargesAmount;

  /// Selected room title from `getHotelDetails` (`block.room_name`).
  final String roomName;

  /// Bed configuration summary (`"2 single beds"`).
  final String bedSummary;

  /// Maximum guests per room (`block.max_occupancy`, defaults to `2`).
  final int maxOccupancyPerRoom;

  /// Concise cancellation policy description shown on the card.
  final String cancellationSummary;

  /// Full policy bullet points displayed when tapping `"More"`.
  final List<String> policyNotes;

  /// UTC epoch milliseconds when the stay was first added to the cart.
  final int addedAtMs;

  /// UTC epoch milliseconds of the most recent update (e.g. roomQty change).
  final int updatedAtMs;

  /// Booking.com `hotel_id` identifying the property in Stay Detail & API calls.
  String get hotelId => listing.id;

  /// Unique Firestore document ID (`cartDocId` if legacy, else `hotelId_arrival_departure`).
  String get id {
    final String? explicit = cartDocId?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    return buildCartItemId(
      hotelId: listing.id,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
    );
  }

  /// Currency code of [nightlyPrice], [totalPrice], and [excludedChargesAmount].
  String get currencyCode => listing.currencyCode;

  /// Effective nights derived from [arrivalDate] and [departureDate] (`>= 1`).
  int get effectiveNights {
    final DateTime? start = DateTime.tryParse(arrivalDate);
    final DateTime? end = DateTime.tryParse(departureDate);
    if (start != null && end != null) {
      final int diff = end.difference(start).inDays;
      if (diff >= 1) return diff;
    }
    return nights < 1 ? 1 : nights;
  }

  /// Total maximum guests covered by [roomQty] rooms (`maxOccupancyPerRoom * roomQty`).
  int get totalGuestsForRooms =>
      (maxOccupancyPerRoom < 1 ? 1 : maxOccupancyPerRoom) * roomQty;

  /// Nightly rate across all selected rooms (`nightlyPrice * roomQty`).
  double get nightlyForSelectedRooms => nightlyPrice * roomQty;

  /// Gross room rate across all selected rooms and [effectiveNights] (before taxes).
  double get totalForSelectedRooms {
    final double perRoomTotal =
        nightlyPrice > 0 ? nightlyPrice * effectiveNights : totalPrice;
    return perRoomTotal * roomQty;
  }

  /// Optional excluded taxes/charges scaled across all selected rooms.
  double? get excludedChargesForSelectedRooms =>
      excludedChargesAmount != null ? excludedChargesAmount! * roomQty : null;

  /// Total stay price including taxes/charges across all selected rooms.
  double get totalWithTaxesForSelectedRooms =>
      totalForSelectedRooms + (excludedChargesForSelectedRooms ?? 0.0);

  /// Upper room-quantity cap enforced by in-cart steppers.
  int get maxSelectableRooms =>
      (availableRooms != null && availableRooms! > 0) ? availableRooms! : 10;

  /// Returns an updated immutable copy of this cart item.
  CartItem copyWith({
    String? cartDocId,
    StayListing? listing,
    String? arrivalDate,
    String? departureDate,
    int? nights,
    int? adults,
    int? roomQty,
    int? availableRooms,
    double? nightlyPrice,
    double? totalPrice,
    double? excludedChargesAmount,
    String? roomName,
    String? bedSummary,
    int? maxOccupancyPerRoom,
    String? cancellationSummary,
    List<String>? policyNotes,
    int? addedAtMs,
    int? updatedAtMs,
  }) {
    return CartItem(
      cartDocId: cartDocId ?? this.cartDocId,
      listing: listing ?? this.listing,
      arrivalDate: arrivalDate ?? this.arrivalDate,
      departureDate: departureDate ?? this.departureDate,
      nights: nights ?? this.nights,
      adults: adults ?? this.adults,
      roomQty: roomQty ?? this.roomQty,
      availableRooms: availableRooms ?? this.availableRooms,
      nightlyPrice: nightlyPrice ?? this.nightlyPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      excludedChargesAmount:
          excludedChargesAmount ?? this.excludedChargesAmount,
      roomName: roomName ?? this.roomName,
      bedSummary: bedSummary ?? this.bedSummary,
      maxOccupancyPerRoom: maxOccupancyPerRoom ?? this.maxOccupancyPerRoom,
      cancellationSummary: cancellationSummary ?? this.cancellationSummary,
      policyNotes: policyNotes ?? this.policyNotes,
      addedAtMs: addedAtMs ?? this.addedAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        cartDocId,
        listing,
        arrivalDate,
        departureDate,
        nights,
        adults,
        roomQty,
        availableRooms,
        nightlyPrice,
        totalPrice,
        excludedChargesAmount,
        roomName,
        bedSummary,
        maxOccupancyPerRoom,
        cancellationSummary,
        policyNotes,
        addedAtMs,
        updatedAtMs,
      ];
}

/// Snapshot emitted by Firestore's `users/{uid}/cart` stream carrying
/// offline-cache and pending-write metadata directly from Firestore.
final class CartSyncSnapshot extends Equatable {
  /// Creates a [CartSyncSnapshot].
  const CartSyncSnapshot({
    required this.items,
    this.isFromCache = false,
    this.hasPendingWrites = false,
  });

  /// Cart items ordered newest-first (`addedAtMs` descending).
  final List<CartItem> items;

  /// `true` when Firestore served the snapshot from its on-device offline cache.
  final bool isFromCache;

  /// `true` when local writes are queued waiting for Firestore acknowledgment.
  final bool hasPendingWrites;

  @override
  List<Object?> get props => <Object?>[items, isFromCache, hasPendingWrites];
}

/// Locale-independent error keys emitted when background cart sync fails.
enum CartSyncErrorKey {
  /// Firestore security rules rejected the cart read or write.
  permissionDenied,

  /// Device is offline or Firestore is temporarily unreachable.
  offline,

  /// Unexpected persistence or network error.
  unknown,
}
