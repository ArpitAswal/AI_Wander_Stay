import 'package:dio/dio.dart';
import 'package:wanderstay/core/network/api_config.dart';

/// Server response returned when creating a Razorpay Order.
final class RazorpayCreatedOrder {
  /// Creates a [RazorpayCreatedOrder].
  const RazorpayCreatedOrder({
    required this.orderId,
    required this.amountMinorUnits,
    required this.currencyCode,
  });

  /// Razorpay Order ID (`order_...`) bound to the transaction.
  final String orderId;

  /// Order total in smallest currency subunit.
  final int amountMinorUnits;

  /// Order ISO currency code (`INR`, `USD`, etc.).
  final String currencyCode;
}

/// Exception thrown by [PaymentBackendDataSource] when order creation or
/// signature verification fails.
final class PaymentBackendException implements Exception {
  /// Creates a [PaymentBackendException].
  const PaymentBackendException(this.message);

  /// Human-readable server or network error message.
  final String message;

  @override
  String toString() => 'PaymentBackendException($message)';
}

/// HTTP client communicating with WanderStay's Vercel/Render payment backend
/// to create Razorpay `order_id`s and verify `{orderId, paymentId, signature}`
/// server-side using `RAZORPAY_KEY_SECRET`.
class PaymentBackendDataSource {
  /// Creates a [PaymentBackendDataSource].
  PaymentBackendDataSource({
    Dio? dio,
    String Function()? baseUrlProvider,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(
                  seconds: ApiConfig.connectTimeoutSeconds,
                ),
                receiveTimeout: const Duration(
                  seconds: ApiConfig.connectTimeoutSeconds,
                ),
                headers: const <String, String>{
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
              ),
            ),
        _baseUrlProvider = baseUrlProvider;

  final Dio _dio;
  final String Function()? _baseUrlProvider;

  /// Normalized configured backend base URL without a trailing slash.
  String get configuredBaseUrl {
    final String raw =
        (_baseUrlProvider?.call() ?? ApiConfig.paymentApiBaseUrl).trim();
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }

  /// Creates a Razorpay Order (`order_...`) via `POST /api/razorpay/orders`.
  Future<RazorpayCreatedOrder> createOrder({
    required String attemptId,
    required int amountMinorUnits,
    required String currencyCode,
    Map<String, dynamic> notes = const <String, dynamic>{},
  }) async {
    final String base = configuredBaseUrl;
    if (base.isEmpty) {
      throw const PaymentBackendException(
        'Payment backend URL is not configured.',
      );
    }

    try {
      final Response<dynamic> response = await _dio.post<dynamic>(
        '$base${ApiConfig.razorpayCreateOrderPath}',
        data: <String, dynamic>{
          'attemptId': attemptId,
          'amountMinorUnits': amountMinorUnits,
          'currencyCode': currencyCode.trim().toUpperCase(),
          'notes': notes,
        },
      );
      final Object? data = response.data;
      if (data is Map<dynamic, dynamic>) {
        final String orderId = (data['orderId'] as String? ?? '').trim();
        if (orderId.isNotEmpty) {
          final Object? rawAmount = data['amountMinorUnits'];
          final int serverAmount =
              rawAmount is num ? rawAmount.toInt() : amountMinorUnits;
          final String serverCurrency =
              (data['currencyCode'] as String? ?? currencyCode)
                  .trim()
                  .toUpperCase();
          return RazorpayCreatedOrder(
            orderId: orderId,
            amountMinorUnits: serverAmount,
            currencyCode: serverCurrency,
          );
        }
      }
      throw const PaymentBackendException(
        'Payment backend returned an invalid order response.',
      );
    } on DioException catch (error) {
      throw PaymentBackendException(_extractDioMessage(error));
    }
  }

  /// Verifies Razorpay's `{orderId, paymentId, signature}` via
  /// `POST /api/razorpay/verify`.
  Future<bool> verifyPayment({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    final String base = configuredBaseUrl;
    if (base.isEmpty) {
      throw const PaymentBackendException(
        'Payment backend URL is not configured.',
      );
    }

    try {
      final Response<dynamic> response = await _dio.post<dynamic>(
        '$base${ApiConfig.razorpayVerifyPaymentPath}',
        data: <String, dynamic>{
          'orderId': orderId.trim(),
          'paymentId': paymentId.trim(),
          'signature': signature.trim(),
        },
      );
      final Object? data = response.data;
      return data is Map<dynamic, dynamic> && data['verified'] == true;
    } on DioException catch (error) {
      throw PaymentBackendException(_extractDioMessage(error));
    }
  }

  static String _extractDioMessage(DioException error) {
    final Object? body = error.response?.data;
    if (body is Map<dynamic, dynamic>) {
      final Object? msg = body['error'];
      if (msg is String && msg.trim().isNotEmpty) {
        return msg.trim();
      }
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Could not reach payment verification server. Please check your connection.';
    }
    return error.message ?? 'Payment verification request failed.';
  }
}
