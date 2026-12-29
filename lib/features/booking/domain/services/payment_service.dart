import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';

/// Contract abstracting Razorpay order creation, checkout launch, and server
/// HMAC signature verification.
abstract interface class PaymentService {
  /// Creates a Razorpay order, opens Checkout for [method], and verifies the
  /// returned `{orderId, paymentId, signature}` against the payment backend.
  Future<PaymentAttemptResult> processPayment({
    required String attemptId,
    required int amountMinorUnits,
    required String currencyCode,
    required String stayDescription,
    required String guestName,
    required String guestEmail,
    required String guestPhone,
    required RazorpayPaymentMethod method,
    String? themeHexColor,
    void Function(PaymentStage stage)? onStageChanged,
  });
}
