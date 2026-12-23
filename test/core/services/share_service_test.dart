import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wanderstay/core/services/share_service.dart';

class _MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

void main() {
  late Directory tempDir;
  late _MockHttpClientAdapter mockAdapter;
  late Dio dio;
  late List<ShareParams> capturedParams;

  setUpAll(() {
    registerFallbackValue(
      RequestOptions(path: 'https://example.com/photo.jpg'),
    );
  });

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('wanderstay_share_test_');
    mockAdapter = _MockHttpClientAdapter();
    dio = Dio()..httpClientAdapter = mockAdapter;
    capturedParams = <ShareParams>[];
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  SharePlusServiceImpl createSubject({
    Future<ShareResult> Function(ShareParams)? onShare,
  }) {
    return SharePlusServiceImpl(
      dio: dio,
      tempDirectoryProvider: () async => tempDir,
      shareInvoker: (ShareParams params) async {
        capturedParams.add(params);
        if (onShare != null) {
          return onShare(params);
        }
        return const ShareResult('shared', ShareResultStatus.success);
      },
    );
  }

  group('SharePlusServiceImpl', () {
    test('shares text-only when imageUrl is null or blank', () async {
      final SharePlusServiceImpl service = createSubject();

      await service.shareContent(
        text: 'Check out Novotel on WanderStay',
        subject: 'Novotel',
        title: 'Novotel',
        imageUrl: '   ',
      );

      expect(capturedParams, hasLength(1));
      expect(capturedParams.single.text, 'Check out Novotel on WanderStay');
      expect(capturedParams.single.subject, 'Novotel');
      expect(capturedParams.single.title, 'Novotel');
      expect(capturedParams.single.files, isNull);
      expect(tempDir.listSync(), isEmpty);
    });

    test(
      'downloads stay image to temp file, attaches XFile with text, and deletes temp file after sharing',
      () async {
        final List<int> fakeJpeg = <int>[0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3];
        when(() => mockAdapter.fetch(any(), any(), any())).thenAnswer(
          (_) async => ResponseBody.fromBytes(
            fakeJpeg,
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>['image/jpeg'],
            },
          ),
        );

        bool existedDuringShare = false;
        List<int>? bytesDuringShare;
        final SharePlusServiceImpl service = createSubject(
          onShare: (ShareParams params) async {
            final XFile sharedFile = params.files!.single;
            final File file = File(sharedFile.path);
            existedDuringShare = file.existsSync();
            bytesDuringShare = file.readAsBytesSync();
            return const ShareResult('shared', ShareResultStatus.success);
          },
        );

        await service.shareContent(
          text: 'Check out Novotel on WanderStay',
          subject: 'Novotel',
          title: 'Novotel',
          imageUrl: 'https://cf.bstatic.com/images/hotel/123.jpg',
        );

        expect(capturedParams, hasLength(1));
        final ShareParams params = capturedParams.single;
        expect(params.text, 'Check out Novotel on WanderStay');
        expect(params.files, hasLength(1));
        expect(params.files!.single.path, endsWith('.jpg'));
        expect(params.files!.single.mimeType, 'image/jpeg');
        expect(existedDuringShare, isTrue);
        expect(bytesDuringShare, fakeJpeg);
        expect(tempDir.listSync(), isEmpty);
      },
    );

    test(
      'falls back to text-only share when image download fails or returns non-image content',
      () async {
        when(() => mockAdapter.fetch(any(), any(), any())).thenAnswer(
          (_) async => ResponseBody.fromBytes(
            Uint8List.fromList('<html>404</html>'.codeUnits),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>['text/html; charset=utf-8'],
            },
          ),
        );

        final SharePlusServiceImpl service = createSubject();

        await service.shareContent(
          text: 'Check out Novotel on WanderStay',
          subject: 'Novotel',
          title: 'Novotel',
          imageUrl: 'https://cf.bstatic.com/images/hotel/missing.jpg',
        );

        expect(capturedParams, hasLength(1));
        expect(capturedParams.single.files, isNull);
        expect(tempDir.listSync(), isEmpty);
      },
    );

    test(
      'deletes temporary image file even when native share sheet throws',
      () async {
        when(() => mockAdapter.fetch(any(), any(), any())).thenAnswer(
          (_) async => ResponseBody.fromBytes(
            <int>[1, 2, 3, 4],
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>['image/png'],
            },
          ),
        );

        final SharePlusServiceImpl service = createSubject(
          onShare: (_) async => throw Exception('platform error'),
        );

        await expectLater(
          () => service.shareContent(
            text: 'Check out Novotel on WanderStay',
            subject: 'Novotel',
            title: 'Novotel',
            imageUrl: 'https://cf.bstatic.com/images/hotel/123.png',
          ),
          throwsException,
        );

        expect(tempDir.listSync(), isEmpty);
      },
    );
  });
}
