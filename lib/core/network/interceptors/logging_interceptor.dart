import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:wanderstay/core/network/api_config.dart';

/// Debug-only HTTP logger that prints method, path, status, and safe errors
/// while masking `X-RapidAPI-Key` so secrets never reach Logcat/console.
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '[DioClient] --> ${options.method} ${options.path} '
        'query=${options.queryParameters} '
        'headers=${_maskSensitiveHeaders(options.headers)}',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      debugPrint(
        '[DioClient] <-- ${response.statusCode} ${response.requestOptions.path}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '[DioClient] <-- ERROR ${err.response?.statusCode ?? err.type.name} '
        '${err.requestOptions.path}: ${err.error ?? err.message}',
      );
    }
    handler.next(err);
  }

  static Map<String, dynamic> _maskSensitiveHeaders(
    Map<String, dynamic> rawHeaders,
  ) {
    final Map<String, dynamic> masked = Map<String, dynamic>.from(rawHeaders);
    if (masked.containsKey(ApiConfig.headerRapidApiKey)) {
      masked[ApiConfig.headerRapidApiKey] = '***MASKED***';
    }
    return masked;
  }
}
