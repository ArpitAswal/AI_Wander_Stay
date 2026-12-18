import 'package:dio/dio.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/network/api_exception.dart';
import 'package:wanderstay/core/network/interceptors/api_key_interceptor.dart';
import 'package:wanderstay/core/network/interceptors/error_mapping_interceptor.dart';
import 'package:wanderstay/core/network/interceptors/logging_interceptor.dart';
import 'package:wanderstay/core/network/interceptors/retry_interceptor.dart';

/// Configured singleton HTTP client wrapping [Dio] with RapidAPI key injection,
/// masked debug logging, transient GET retries, and typed [ApiException] mapping.
class DioClient {
  /// Creates a [DioClient] with optional overrides for unit tests.
  DioClient({
    Dio? dio,
    String? apiKey,
    Duration? retryDelay,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConfig.baseUrl,
                connectTimeout: const Duration(
                  seconds: ApiConfig.connectTimeoutSeconds,
                ),
                receiveTimeout: const Duration(
                  seconds: ApiConfig.receiveTimeoutSeconds,
                ),
                headers: const <String, dynamic>{
                  'Accept': 'application/json',
                },
              ),
            ) {
    // Attach WanderStay interceptors once if the injected Dio has none yet.
    if (dio == null) {
      _dio.interceptors.addAll(<Interceptor>[
        ApiKeyInterceptor(apiKey: apiKey),
        LoggingInterceptor(),
        RetryInterceptor(
          _dio,
          retryDelay: retryDelay ?? const Duration(milliseconds: 450),
        ),
        ErrorMappingInterceptor(),
      ]);
    }
  }

  final Dio _dio;

  /// Underlying [Dio] instance exposed strictly for tests/advanced overrides.
  Dio get rawDio => _dio;

  /// Performs an HTTP `GET` request to [path] with optional [queryParameters]
  /// and guarantees any network/API error throws a typed [ApiException].
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
      final dynamic body = response.data;
      if (body is Map<String, dynamic>) {
        if (body['status'] == false) {
          final String msg = (body['message'] as String?)?.trim() ??
              'Booking API returned an unsuccessful status.';
          throw BadResponseApiException(msg, statusCode: response.statusCode);
        }
        return body;
      }
      throw BadResponseApiException(
        'Unexpected JSON structure from $path.',
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } catch (_) {
      throw const UnknownApiException();
    }
  }
}
