import 'package:dio/dio.dart';
import 'package:wanderstay/core/network/api_exception.dart';

/// Terminal interceptor normalizing raw [DioException] failures into strongly
/// typed [ApiException] values stored in `DioException.error`.
class ErrorMappingInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.error is ApiException) {
      handler.next(err);
      return;
    }

    final ApiException mapped = ApiException.fromDioException(err);
    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: mapped,
        message: mapped.message,
      ),
    );
  }
}
