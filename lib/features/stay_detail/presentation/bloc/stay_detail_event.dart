import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Event hierarchy processed by `StayDetailBloc`.
sealed class StayDetailEvent extends Equatable {
  /// Creates a [StayDetailEvent].
  const StayDetailEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

/// Initial event loading `getHotelDetails` for [stayId] with Explore/Search
/// dates and optional guest parameters.
final class StayDetailStarted extends StayDetailEvent {
  /// Creates a [StayDetailStarted] event.
  const StayDetailStarted({
    required this.stayId,
    this.previewListing,
    this.arrivalDate,
    this.departureDate,
    this.adults = 1,
    this.roomQty = 1,
  });

  /// Target Booking.com `hotel_id`.
  final String stayId;

  /// Optional list-card preview carried from Explore/Section/Search.
  final StayListing? previewListing;

  /// Check-in date selected on Explore/Search (`null` falls back to tomorrow).
  final DateTime? arrivalDate;

  /// Check-out date selected on Explore/Search (`null` falls back to +3 nights).
  final DateTime? departureDate;

  /// Guest adult count (`>= 1`).
  final int adults;

  /// Requested room count (`>= 1`).
  final int roomQty;

  @override
  List<Object?> get props => <Object?>[
        stayId,
        previewListing,
        arrivalDate,
        departureDate,
        adults,
        roomQty,
      ];
}

/// Retries loading `getHotelDetails` after a transient network/server failure.
final class StayDetailRetried extends StayDetailEvent {
  /// Creates a [StayDetailRetried] event.
  const StayDetailRetried();
}

/// Updates the selected [roomQty] on the device without extra API calls,
/// clamping to `1 .. availableRooms` and recalculating the bottom-bar total.
final class StayDetailRoomQtyChanged extends StayDetailEvent {
  /// Creates a [StayDetailRoomQtyChanged] event.
  const StayDetailRoomQtyChanged(this.roomQty);

  /// Requested number of rooms.
  final int roomQty;

  @override
  List<Object?> get props => <Object?>[roomQty];
}
