import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';

/// Lifecycle states of `/booking/payment`.
enum PaymentStatus {
  /// Initial state showing centered booking total & `Ready to pay` / `Explore stays`.
  idle,

  /// Order creation, Razorpay Checkout, verification, or Firestore batch save is in flight.
  processing,

  /// Razorpay error, cancellation, or signature verification failure (stay kept in cart).
  failed,

  /// Referenced Booking Profile was deleted/invalidated before Pay; return to Checkout.
  missingProfile,

  /// Razorpay payment verified AND Firestore booking + cart removal batch committed.
  confirmed,

  /// Razorpay payment verified AND booking is saved in local reconciliation queue.
  confirmedPendingSync,
}

/// Sub-phase shown inside the blocking `LoadingOverlay` during payment.
enum PaymentProcessingPhase {
  /// Creating Razorpay `order_id` on the Vercel/Render payment backend.
  creatingOrder,

  /// Opening / awaiting Razorpay Checkout callback.
  authorizing,

  /// Verifying `{orderId, paymentId, signature}` on the payment backend.
  verifying,

  /// Writing confirmed bookings and clearing cart atomically.
  confirming,
}

/// Immutable state managed by `PaymentCubit`.
final class PaymentState extends Equatable {
  /// Creates a [PaymentState].
  const PaymentState({
    this.selectedMethod,
    this.status = PaymentStatus.idle,
    this.processingPhase = PaymentProcessingPhase.creatingOrder,
    this.attemptId,
    this.paymentId,
    this.orderId,
    this.failureMessage,
    this.failureWasCancelled = false,
    this.failureWasMissingKey = false,
    this.failureWasMissingBackendUrl = false,
    this.confirmedBookings = const <BookingRecord>[],
  });

  /// Payment method picked inside Razorpay payment options bottom sheet.
  final RazorpayPaymentMethod? selectedMethod;

  /// Current payment lifecycle state.
  final PaymentStatus status;

  /// Active overlay step while [status] is [PaymentStatus.processing].
  final PaymentProcessingPhase processingPhase;

  /// Active payment attempt ID bound to the current payment/reconcile cycle.
  final String? attemptId;

  /// Verified Razorpay payment ID (`pay_...`) captured on success.
  final String? paymentId;

  /// Verified Razorpay order ID (`order_...`) captured on success.
  final String? orderId;

  /// Optional gateway/verification error message.
  final String? failureMessage;

  /// `true` when failure resulted from guest cancelling Razorpay checkout.
  final bool failureWasCancelled;

  /// `true` when `RAZORPAY_KEY_ID` was omitted from build configuration.
  final bool failureWasMissingKey;

  /// `true` when `PAYMENT_API_BASE_URL` was omitted from build configuration.
  final bool failureWasMissingBackendUrl;

  /// Confirmed (or locally queued) bookings emitted on success.
  final List<BookingRecord> confirmedBookings;

  /// `true` while any payment stage is in flight.
  bool get isProcessing => status == PaymentStatus.processing;

  /// `true` once payment succeeded and verified (cloud-synced or pending local sync).
  bool get isSuccess =>
      status == PaymentStatus.confirmed ||
      status == PaymentStatus.confirmedPendingSync;

  /// Returns an updated immutable copy of [PaymentState].
  PaymentState copyWith({
    RazorpayPaymentMethod? selectedMethod,
    PaymentStatus? status,
    PaymentProcessingPhase? processingPhase,
    String? attemptId,
    bool clearAttemptId = false,
    String? paymentId,
    bool clearPaymentId = false,
    String? orderId,
    bool clearOrderId = false,
    String? failureMessage,
    bool clearFailure = false,
    bool? failureWasCancelled,
    bool? failureWasMissingKey,
    bool? failureWasMissingBackendUrl,
    List<BookingRecord>? confirmedBookings,
  }) {
    return PaymentState(
      selectedMethod: selectedMethod ?? this.selectedMethod,
      status: status ?? this.status,
      processingPhase: processingPhase ?? this.processingPhase,
      attemptId: clearAttemptId ? null : (attemptId ?? this.attemptId),
      paymentId: clearPaymentId ? null : (paymentId ?? this.paymentId),
      orderId: clearOrderId ? null : (orderId ?? this.orderId),
      failureMessage:
          clearFailure ? null : (failureMessage ?? this.failureMessage),
      failureWasCancelled: clearFailure
          ? false
          : (failureWasCancelled ?? this.failureWasCancelled),
      failureWasMissingKey: clearFailure
          ? false
          : (failureWasMissingKey ?? this.failureWasMissingKey),
      failureWasMissingBackendUrl: clearFailure
          ? false
          : (failureWasMissingBackendUrl ?? this.failureWasMissingBackendUrl),
      confirmedBookings: confirmedBookings ?? this.confirmedBookings,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        selectedMethod,
        status,
        processingPhase,
        attemptId,
        paymentId,
        orderId,
        failureMessage,
        failureWasCancelled,
        failureWasMissingKey,
        failureWasMissingBackendUrl,
        confirmedBookings,
      ];
}
