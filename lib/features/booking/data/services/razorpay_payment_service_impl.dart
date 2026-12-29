import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/features/booking/data/datasources/payment_backend_datasource.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';
import 'package:wanderstay/features/booking/domain/services/payment_service.dart';

/// Production `razorpay_flutter` implementation of [PaymentService] backed by
/// WanderStay's Vercel/Render payment backend for `order_id` creation and
/// `HMAC-SHA256` signature verification.
class RazorpayPaymentServiceImpl implements PaymentService {
  /// Creates a [RazorpayPaymentServiceImpl].
  RazorpayPaymentServiceImpl({
    PaymentBackendDataSource? backendDataSource,
    Razorpay Function()? razorpayFactory,
    String Function()? keyProvider,
  })  : _backendDataSource = backendDataSource ?? PaymentBackendDataSource(),
        _razorpayFactory = razorpayFactory ?? Razorpay.new,
        _keyProvider = keyProvider;

  final PaymentBackendDataSource _backendDataSource;
  final Razorpay Function() _razorpayFactory;
  final String Function()? _keyProvider;

  @override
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
  }) async {
    final String keyId =
        (_keyProvider?.call() ?? ApiConfig.razorpayKeyId).trim();
    if (keyId.isEmpty) {
      return PaymentAttemptResult(
        succeeded: false,
        attemptId: attemptId,
        methodLabel: method.displayLabel,
        isMissingKey: true,
        errorMessage: 'Razorpay key is not configured.',
      );
    }

    if (_backendDataSource.configuredBaseUrl.isEmpty) {
      return PaymentAttemptResult(
        succeeded: false,
        attemptId: attemptId,
        methodLabel: method.displayLabel,
        isMissingBackendUrl: true,
        errorMessage: 'Payment backend URL is not configured.',
      );
    }

    if (amountMinorUnits <= 0) {
      return PaymentAttemptResult(
        succeeded: false,
        attemptId: attemptId,
        methodLabel: method.displayLabel,
        errorMessage: 'Invalid booking amount.',
      );
    }

    // 1. Create an authentic Razorpay Order server-side so Checkout binds to
    // a real `order_id` and enforces exact amount & currency.
    onStageChanged?.call(PaymentStage.creatingOrder);
    final RazorpayCreatedOrder createdOrder;
    try {
      createdOrder = await _backendDataSource.createOrder(
        attemptId: attemptId,
        amountMinorUnits: amountMinorUnits,
        currencyCode: currencyCode,
        notes: <String, dynamic>{
          'stay': stayDescription,
          'selected_method': method.name,
        },
      );
    } on PaymentBackendException catch (error) {
      return PaymentAttemptResult(
        succeeded: false,
        attemptId: attemptId,
        methodLabel: method.displayLabel,
        errorMessage: error.message,
      );
    }

    // 2. Open Razorpay Checkout pre-bound to `createdOrder.orderId`.
    onStageChanged?.call(PaymentStage.authorizing);
    final Completer<PaymentAttemptResult> checkoutCompleter =
        Completer<PaymentAttemptResult>();
    final Razorpay razorpay = _razorpayFactory();

    void cleanupAndComplete(PaymentAttemptResult result) {
      try {
        razorpay.clear();
      } catch (e) {
        debugPrint('[RazorpayPaymentService] clear warning: $e');
      }
      if (!checkoutCompleter.isCompleted) {
        checkoutCompleter.complete(result);
      }
    }

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (Object? event) {
      final PaymentSuccessResponse? res =
          event is PaymentSuccessResponse ? event : null;
      final String returnedOrderId = (res?.orderId ?? '').trim();
      cleanupAndComplete(
        PaymentAttemptResult(
          succeeded: true,
          attemptId: attemptId,
          paymentId: (res?.paymentId ?? '').trim(),
          orderId: returnedOrderId.isNotEmpty
              ? returnedOrderId
              : createdOrder.orderId,
          signature: (res?.signature ?? '').trim(),
          methodLabel: method.displayLabel,
        ),
      );
    });

    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (Object? event) {
      final PaymentFailureResponse? res =
          event is PaymentFailureResponse ? event : null;
      final bool cancelled = res?.code == Razorpay.PAYMENT_CANCELLED;
      cleanupAndComplete(
        PaymentAttemptResult(
          succeeded: false,
          attemptId: attemptId,
          orderId: createdOrder.orderId,
          methodLabel: method.displayLabel,
          errorCode: res?.code,
          errorMessage: res?.message,
          isCancelled: cancelled,
        ),
      );
    });

    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (Object? event) {
      final ExternalWalletResponse? res =
          event is ExternalWalletResponse ? event : null;
      cleanupAndComplete(
        PaymentAttemptResult(
          succeeded: false,
          attemptId: attemptId,
          orderId: createdOrder.orderId,
          methodLabel: res?.walletName ?? method.displayLabel,
          errorMessage:
              'External wallet ${res?.walletName ?? ''} requires completion inside Razorpay Checkout.',
        ),
      );
    });

    final String normalizedPhone =
        guestPhone.replaceAll(RegExp(r'[^0-9+]'), '');

    final Map<String, Object?> options = <String, Object?>{
      'key': keyId,
      'order_id': createdOrder.orderId,
      'amount': createdOrder.amountMinorUnits,
      'currency': createdOrder.currencyCode,
      'name': 'WanderStay',
      'description': stayDescription,
      'timeout': 300,
      'send_sms_hash': true,
      if (themeHexColor != null && themeHexColor.isNotEmpty)
        'theme': <String, String>{'color': themeHexColor},
      'prefill': <String, String>{
        'name': guestName,
        'email': guestEmail,
        if (normalizedPhone.isNotEmpty) 'contact': normalizedPhone,
      },
      'method': <String, bool>{
        'upi': method.channel == 'upi',
        'card': method.channel == 'card',
        'wallet': method.channel == 'wallet',
        'netbanking': method.channel == 'netbanking',
        'paylater': method.channel == 'paylater',
      },
      'notes': <String, String>{
        'attempt_id': attemptId,
        'selected_method': method.name,
      },
    };

    try {
      razorpay.open(options);
    } catch (error) {
      cleanupAndComplete(
        PaymentAttemptResult(
          succeeded: false,
          attemptId: attemptId,
          orderId: createdOrder.orderId,
          methodLabel: method.displayLabel,
          errorMessage: error.toString(),
        ),
      );
    }

    final PaymentAttemptResult checkoutResult = await checkoutCompleter.future;
    if (!checkoutResult.succeeded) {
      return checkoutResult;
    }

    // 3. Verify `{orderId, paymentId, signature}` server-side with HMAC-SHA256
    // before allowing the app to write any confirmed booking.
    final String finalOrderId =
        (checkoutResult.orderId ?? createdOrder.orderId).trim();
    final String finalPaymentId = (checkoutResult.paymentId ?? '').trim();
    final String finalSignature = (checkoutResult.signature ?? '').trim();
    if (finalOrderId.isEmpty ||
        finalPaymentId.isEmpty ||
        finalSignature.isEmpty) {
      return PaymentAttemptResult(
        succeeded: false,
        attemptId: attemptId,
        orderId: finalOrderId,
        paymentId: finalPaymentId,
        methodLabel: method.displayLabel,
        errorMessage: 'Incomplete payment verification parameters returned.',
      );
    }

    onStageChanged?.call(PaymentStage.verifying);
    try {
      final bool verified = await _backendDataSource.verifyPayment(
        orderId: finalOrderId,
        paymentId: finalPaymentId,
        signature: finalSignature,
      );
      if (!verified) {
        return PaymentAttemptResult(
          succeeded: false,
          attemptId: attemptId,
          orderId: finalOrderId,
          paymentId: finalPaymentId,
          methodLabel: method.displayLabel,
          errorMessage: 'Payment signature verification failed.',
        );
      }
      return PaymentAttemptResult(
        succeeded: true,
        attemptId: attemptId,
        paymentId: finalPaymentId,
        orderId: finalOrderId,
        signature: finalSignature,
        methodLabel: method.displayLabel,
      );
    } on PaymentBackendException catch (error) {
      return PaymentAttemptResult(
        succeeded: false,
        attemptId: attemptId,
        orderId: finalOrderId,
        paymentId: finalPaymentId,
        methodLabel: method.displayLabel,
        errorMessage: error.message,
      );
    }
  }
}
