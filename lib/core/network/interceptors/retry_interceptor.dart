import 'package:dio/dio.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/network/api_exception.dart';

/// Retries transient idempotent `GET` requests (timeouts, connection hiccups,
/// or 5xx responses) with short linear backoff up to [maxRetries].
///
/// Never retries auth failures (`401`/`403`), missing API keys, cancellations,
/// or `429` rate limits so RapidAPI quota isn't wasted.
class RetryInterceptor extends Interceptor {
  /// Creates a [RetryInterceptor] executing retries via [_dio].
  RetryInterceptor(
    this._dio, {
    this.maxRetries = ApiConfig.maxRetries,
    this.retryDelay = const Duration(milliseconds: 450),
  });

  final Dio _dio;

  /// Maximum number of retry attempts per request.
  final int maxRetries;

  /// Base delay multiplier applied between retry attempts (`attempt * retryDelay`).
  final Duration retryDelay;

  static const String _retryCountExtraKey = '_retryAttemptCount';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final RequestOptions options = err.requestOptions;
    final int currentAttempt =
        (options.extra[_retryCountExtraKey] as int?) ?? 0;

    if (!_shouldRetry(err) || currentAttempt >= maxRetries) {
      handler.next(err);
      return;
    }

    final int nextAttempt = currentAttempt + 1;
    options.extra[_retryCountExtraKey] = nextAttempt;

    await Future<void>.delayed(retryDelay * nextAttempt);

    try {
      final Response<dynamic> response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _shouldRetry(DioException err) {
    if (err.requestOptions.method.toUpperCase() != 'GET') return false;
    if (err.error is MissingApiKeyException) return false;

    return switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError =>
        true,
      DioExceptionType.badResponse => (err.response?.statusCode ?? 0) >= 500,
      DioExceptionType.cancel ||
      DioExceptionType.badCertificate ||
      DioExceptionType.transformTimeout ||
      DioExceptionType.unknown =>
        false,
    };
  }
}
