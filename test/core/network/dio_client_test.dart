import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/network/api_exception.dart';
import 'package:wanderstay/core/network/dio_client.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this._onFetch);

  final Future<ResponseBody> Function(RequestOptions options) _onFetch;
  int callCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    callCount++;
    return _onFetch(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('DioClient & RapidAPI interceptors', () {
    test('rejects immediately with MissingApiKeyException when key is blank',
        () async {
      final DioClient client = DioClient(
        apiKey: '',
        retryDelay: Duration.zero,
      );
      final _StubAdapter adapter = _StubAdapter((_) async {
        return ResponseBody.fromString('{}', 200);
      });
      client.rawDio.httpClientAdapter = adapter;

      await expectLater(
        () => client.get(ApiConfig.searchDestinationPath),
        throwsA(isA<MissingApiKeyException>()),
      );
      expect(adapter.callCount, 0);
    });

    test('injects X-RapidAPI-Key + X-RapidAPI-Host and parses JSON map',
        () async {
      final DioClient client = DioClient(
        apiKey: 'test-key-123',
        retryDelay: Duration.zero,
      );
      RequestOptions? captured;
      client.rawDio.httpClientAdapter =
          _StubAdapter((RequestOptions options) async {
        captured = options;
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{'status': true, 'data': <dynamic>[]}),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });

      final Map<String, dynamic> body = await client.get(
        ApiConfig.searchDestinationPath,
        queryParameters: <String, dynamic>{'query': 'Mumbai'},
      );

      expect(body['status'], isTrue);
      expect(captured?.headers[ApiConfig.headerRapidApiKey], 'test-key-123');
      expect(
        captured?.headers[ApiConfig.headerRapidApiHost],
        ApiConfig.rapidApiHost,
      );
    });

    test('retries transient GET 500 up to maxRetries then succeeds', () async {
      final DioClient client = DioClient(
        apiKey: 'test-key-123',
        retryDelay: Duration.zero,
      );
      int attempts = 0;
      client.rawDio.httpClientAdapter =
          _StubAdapter((RequestOptions options) async {
        attempts++;
        if (attempts < 3) {
          return ResponseBody.fromString('error', 500);
        }
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{'status': true, 'data': <dynamic>[]}),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });

      final Map<String, dynamic> res =
          await client.get(ApiConfig.getSortByPath);
      expect(res['status'], isTrue);
      expect(attempts, 3);
    });

    test('does NOT retry HTTP 429 and maps to RateLimitApiException', () async {
      final DioClient client = DioClient(
        apiKey: 'test-key-123',
        retryDelay: Duration.zero,
      );
      final _StubAdapter adapter = _StubAdapter((_) async {
        return ResponseBody.fromString('rate limited', 429);
      });
      client.rawDio.httpClientAdapter = adapter;

      await expectLater(
        () => client.get(ApiConfig.searchHotelsPath),
        throwsA(isA<RateLimitApiException>()),
      );
      expect(adapter.callCount, 1);
    });
  });
}
