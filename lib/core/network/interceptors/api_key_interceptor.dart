import 'package:dio/dio.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/network/api_exception.dart';

/// Injects RapidAPI authentication headers (`X-RapidAPI-Key` & `X-RapidAPI-Host`)
/// onto every outbound request (`CLAUDE.md §2 & §7`).
class ApiKeyInterceptor extends Interceptor {
  /// Creates an [ApiKeyInterceptor] using an optional [apiKey] override
  /// (defaults to compile-time `ApiConfig.rapidApiKey`).
  ApiKeyInterceptor({String? apiKey})
      : _apiKey = (apiKey ?? ApiConfig.rapidApiKey).trim();

  final String _apiKey;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_apiKey.isEmpty) {
      // Fail fast locally without hitting RapidAPI with blank headers.
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          error: const MissingApiKeyException(),
        ),
      );
      return;
    }

    options.headers[ApiConfig.headerRapidApiKey] = _apiKey;
    options.headers[ApiConfig.headerRapidApiHost] = ApiConfig.rapidApiHost;
    handler.next(options);
  }
}
