import 'dart:io';

import 'package:dio/dio.dart';

/// Single sealed exception hierarchy for all RapidAPI / HTTP network errors
/// across WanderStay (`personas/planner.md` §3).
///
/// Mapped inside `ErrorMappingInterceptor` and `DioClient` so repositories
/// never leak raw `DioException` internals to BLoCs or widgets.
sealed class ApiException implements Exception {
  /// Creates an [ApiException] with a safe internal diagnostic [message].
  const ApiException(this.message, {this.statusCode});

  /// Safe, human-readable message describing the network/API failure.
  final String message;

  /// Optional HTTP status code returned by the server (`401`, `429`, `500`, etc.).
  final int? statusCode;

  /// Maps a raw [DioException] into its typed [ApiException] variant.
  factory ApiException.fromDioException(DioException error) {
    final Object? embedded = error.error;
    if (embedded is ApiException) return embedded;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkTimeoutApiException();
      case DioExceptionType.connectionError:
        return const NoConnectionApiException();
      case DioExceptionType.cancel:
        return const CancelledApiException();
      case DioExceptionType.badResponse:
        final int? code = error.response?.statusCode;
        return switch (code) {
          401 || 403 => UnauthorizedApiException(statusCode: code),
          429 => RateLimitApiException(
              'Too many API requests right now. Please try again shortly.',
              _parseRetryAfter(error.response?.headers.value('retry-after')),
            ),
          final int c when c >= 500 => ServerApiException(statusCode: c),
          _ => BadResponseApiException(
              'Request failed with status ${code ?? 'unknown'}.',
              statusCode: code,
            ),
        };
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const UnknownApiException();
    }
  }

  @override
  String toString() => '$runtimeType(statusCode: $statusCode, $message)';
}

/// Request exceeded connect, send, or receive timeout thresholds.
final class NetworkTimeoutApiException extends ApiException {
  /// Creates a [NetworkTimeoutApiException].
  const NetworkTimeoutApiException([
    super.message = 'Request timed out. Check your internet connection.',
  ]);
}

/// Device has no network route or DNS failed to resolve the host.
final class NoConnectionApiException extends ApiException {
  /// Creates a [NoConnectionApiException].
  const NoConnectionApiException([
    super.message = 'No internet connection available.',
  ]);
}

/// RapidAPI subscription key is missing (`RAPIDAPI_KEY` not supplied at build/run).
final class MissingApiKeyException extends ApiException {
  /// Creates a [MissingApiKeyException].
  const MissingApiKeyException([
    super.message =
        'RapidAPI key is missing. Run with --dart-define-from-file=.env.',
  ]);
}

/// Server rejected credentials or subscription (`401` / `403`).
final class UnauthorizedApiException extends ApiException {
  /// Creates an [UnauthorizedApiException].
  const UnauthorizedApiException({
    super.statusCode = 403,
  }) : super(
            'API access denied. Please check subscription or contact support.');
}

/// RapidAPI quota or rate-limit cap hit (`429 Too Many Requests`).
final class RateLimitApiException extends ApiException {
  /// Creates a [RateLimitApiException].
  const RateLimitApiException([
    super.message =
        'Too many API requests right now. Please try again shortly.',
    this.retryAfter,
  ]) : super(statusCode: 429);

  /// Optional server-provided cooldown from the `Retry-After` HTTP header.
  final Duration? retryAfter;

  @override
  String toString() =>
      '$runtimeType(statusCode: $statusCode, retryAfter: $retryAfter, $message)';
}

Duration? _parseRetryAfter(String? rawHeader) {
  if (rawHeader == null) return null;
  final String trimmed = rawHeader.trim();
  if (trimmed.isEmpty) return null;

  final int? seconds = int.tryParse(trimmed);
  if (seconds != null) {
    return Duration(seconds: seconds < 0 ? 0 : seconds);
  }

  try {
    final DateTime retryAt = HttpDate.parse(trimmed).toUtc();
    final Duration diff = retryAt.difference(DateTime.now().toUtc());
    return diff.isNegative ? Duration.zero : diff;
  } catch (_) {
    return null;
  }
}

/// Upstream server returned an internal error (`5xx`).
final class ServerApiException extends ApiException {
  /// Creates a [ServerApiException].
  const ServerApiException({
    super.statusCode = 500,
  }) : super('Service is temporarily unavailable. Please try again shortly.');
}

/// Malformed request or unexpected client status (`4xx` other than 401/403/429).
final class BadResponseApiException extends ApiException {
  /// Creates a [BadResponseApiException].
  const BadResponseApiException(
    super.message, {
    super.statusCode,
  });
}

/// Request was explicitly cancelled before completion.
final class CancelledApiException extends ApiException {
  /// Creates a [CancelledApiException].
  const CancelledApiException([super.message = 'Request cancelled.']);
}

/// Requested property details were not found in local/bundled cache while
/// `useCache` is active (or returned empty from the details endpoint).
final class StayDetailsUnavailableException extends ApiException {
  /// Creates a [StayDetailsUnavailableException].
  const StayDetailsUnavailableException([
    super.message = 'Stay details are not available in cache right now.',
  ]);
}

/// Unexpected or unmapped HTTP/transport error.
final class UnknownApiException extends ApiException {
  /// Creates an [UnknownApiException].
  const UnknownApiException([
    super.message = 'Unexpected network failure. Please try again.',
  ]);
}
