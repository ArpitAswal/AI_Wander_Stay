import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/booking/domain/entities/checkout_models.dart';
import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';

/// Base sealed event class for `CheckoutBloc`.
sealed class CheckoutEvent extends Equatable {
  /// Creates a [CheckoutEvent].
  const CheckoutEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

/// Dispatched when opening `CheckoutScreen` from Stay Detail or Cart (or
/// resuming via post-auth/email-verification deep link redirect).
final class CheckoutStarted extends CheckoutEvent {
  /// Creates a [CheckoutStarted].
  const CheckoutStarted({
    required this.source,
    this.stayId,
    this.arrivalDate,
    this.departureDate,
    this.adults = 1,
    this.roomQty = 1,
    this.args,
  });

  /// Entry path (`detail` vs `cart`).
  final CheckoutSource source;

  /// Booking.com `hotel_id` when [source] is [CheckoutSource.detail].
  final String? stayId;

  /// Optional arrival date parsed from URL query parameters or args.
  final DateTime? arrivalDate;

  /// Optional departure date parsed from URL query parameters or args.
  final DateTime? departureDate;

  /// Optional adult count parsed from URL query parameters or args.
  final int adults;

  /// Optional room quantity parsed from URL query parameters or args.
  final int roomQty;

  /// Optional in-memory arguments forwarded when navigating directly.
  final CheckoutArgs? args;

  @override
  List<Object?> get props => <Object?>[
        source,
        stayId,
        arrivalDate,
        departureDate,
        adults,
        roomQty,
        args,
      ];
}

/// Re-fetches stay pricing via `StayDetailRepository` to ensure displayed rates
/// reflect current availability before proceeding to payment.
final class CheckoutRateRechecked extends CheckoutEvent {
  /// Creates a [CheckoutRateRechecked].
  const CheckoutRateRechecked();
}

/// Updates editable guest contact values (`guestName`, `guestEmail`, `guestPhone`).
final class CheckoutGuestDetailsChanged extends CheckoutEvent {
  /// Creates a [CheckoutGuestDetailsChanged].
  const CheckoutGuestDetailsChanged({
    this.guestName,
    this.guestEmail,
    this.guestPhone,
  });

  /// Updated guest full name (`null` keeps existing value).
  final String? guestName;

  /// Updated guest email (`null` keeps existing value).
  final String? guestEmail;

  /// Updated guest phone number (`null` keeps existing value).
  final String? guestPhone;

  @override
  List<Object?> get props => <Object?>[guestName, guestEmail, guestPhone];
}

/// Dispatched once a Check-in Profile is active to launch the Payment flow.
final class CheckoutSubmitted extends CheckoutEvent {
  /// Creates a [CheckoutSubmitted].
  const CheckoutSubmitted({
    this.checkinProfile,
  });

  /// Active Check-in Verification profile bound to this booking.
  final CheckinProfile? checkinProfile;

  @override
  List<Object?> get props => <Object?>[checkinProfile];
}
