import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/booking/domain/entities/checkout_models.dart';

/// Immutable UI & navigation state emitted by `CheckoutBloc`.
final class CheckoutState extends Equatable {
  /// Creates a [CheckoutState].
  const CheckoutState({
    this.status = CheckoutStatus.initial,
    this.source = CheckoutSource.detail,
    this.stays = const <CheckoutStaySummary>[],
    this.rateStatus = CheckoutRateStatus.unverified,
    this.guestName = '',
    this.guestEmail = '',
    this.guestPhone = '',
    this.pendingPaymentArgs,
    this.paymentLaunchSequence = 0,
  });

  /// Current load lifecycle state (`initial`, `loading`, `ready`, `unavailable`).
  final CheckoutStatus status;

  /// Entry flow (`detail` shows one stay; `cart` shows all cart stays).
  final CheckoutSource source;

  /// Stays being checked out alongside optional refreshed rate details.
  final List<CheckoutStaySummary> stays;

  /// Pre-payment rate verification status.
  final CheckoutRateStatus rateStatus;

  /// Editable guest full name (prefilled from account).
  final String guestName;

  /// Editable guest email (prefilled from account).
  final String guestEmail;

  /// Editable required guest phone number.
  final String guestPhone;

  /// Populated when `CheckoutSubmitted` triggers navigation to Payment UI.
  final CheckoutPaymentArgs? pendingPaymentArgs;

  /// Monotonically incremented each time Checkout is ready to open Payment UI.
  final int paymentLaunchSequence;

  /// Total number of rooms summed across [stays].
  int get totalRooms => stays.fold<int>(
        0,
        (int sum, CheckoutStaySummary stay) => sum + stay.item.roomQty,
      );

  /// `true` when at least one stay's refreshed total differs from snapshot.
  bool get hasAnyRateUpdate =>
      stays.any((CheckoutStaySummary stay) => stay.hasRateChange);

  /// Returns an updated immutable copy of [CheckoutState].
  CheckoutState copyWith({
    CheckoutStatus? status,
    CheckoutSource? source,
    List<CheckoutStaySummary>? stays,
    CheckoutRateStatus? rateStatus,
    String? guestName,
    String? guestEmail,
    String? guestPhone,
    CheckoutPaymentArgs? pendingPaymentArgs,
    bool clearPendingPayment = false,
    int? paymentLaunchSequence,
  }) {
    return CheckoutState(
      status: status ?? this.status,
      source: source ?? this.source,
      stays: stays ?? this.stays,
      rateStatus: rateStatus ?? this.rateStatus,
      guestName: guestName ?? this.guestName,
      guestEmail: guestEmail ?? this.guestEmail,
      guestPhone: guestPhone ?? this.guestPhone,
      pendingPaymentArgs: clearPendingPayment
          ? null
          : (pendingPaymentArgs ?? this.pendingPaymentArgs),
      paymentLaunchSequence:
          paymentLaunchSequence ?? this.paymentLaunchSequence,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        source,
        stays,
        rateStatus,
        guestName,
        guestEmail,
        guestPhone,
        pendingPaymentArgs,
        paymentLaunchSequence,
      ];
}
