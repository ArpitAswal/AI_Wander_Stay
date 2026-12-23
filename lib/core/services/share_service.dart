import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Function signature for resolving the OS temporary directory.
typedef TempDirectoryProvider = Future<Directory> Function();

/// Function signature wrapping `SharePlus.instance.share` for testability.
typedef SharePlusInvoker = Future<ShareResult> Function(ShareParams params);

/// Abstraction over the native OS share sheet (`ACTION_SEND` on Android,
/// `UIActivityViewController` on iOS) so presentation layers remain testable
/// without invoking platform channels.
abstract interface class ShareService {
  /// Opens the native share bottom sheet with [text], optional [subject],
  /// optional [title], optional remote [imageUrl] (downloaded to a temporary
  /// file and deleted once the share sheet completes), and iPad/macOS popover
  /// anchor [sharePositionOrigin].
  Future<void> shareContent({
    required String text,
    String? subject,
    String? title,
    String? imageUrl,
    Rect? sharePositionOrigin,
  });
}

/// Default [ShareService] implementation backed by `share_plus`.
class SharePlusServiceImpl implements ShareService {
  /// Creates a [SharePlusServiceImpl] with optional overrides for tests.
  SharePlusServiceImpl({
    Dio? dio,
    TempDirectoryProvider? tempDirectoryProvider,
    SharePlusInvoker? shareInvoker,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 4),
                receiveTimeout: const Duration(seconds: 5),
                followRedirects: true,
              ),
            ),
        _tempDirectoryProvider = tempDirectoryProvider ?? getTemporaryDirectory,
        _shareInvoker = shareInvoker ?? SharePlus.instance.share;

  static const int _maxShareImageBytes = 10 * 1024 * 1024;

  static const Map<String, ({String ext, String mimeType})> _mimeTypeFormats =
      <String, ({String ext, String mimeType})>{
    'image/jpeg': (ext: 'jpg', mimeType: 'image/jpeg'),
    'image/jpg': (ext: 'jpg', mimeType: 'image/jpeg'),
    'image/png': (ext: 'png', mimeType: 'image/png'),
    'image/webp': (ext: 'webp', mimeType: 'image/webp'),
    'image/gif': (ext: 'gif', mimeType: 'image/gif'),
  };

  final Dio _dio;
  final TempDirectoryProvider _tempDirectoryProvider;
  final SharePlusInvoker _shareInvoker;

  @override
  Future<void> shareContent({
    required String text,
    String? subject,
    String? title,
    String? imageUrl,
    Rect? sharePositionOrigin,
  }) async {
    final ({File file, String mimeType})? downloadedImage =
        await _tryDownloadTempImage(imageUrl);

    try {
      await _shareInvoker(
        ShareParams(
          text: text,
          subject: subject,
          title: title,
          files: downloadedImage != null
              ? <XFile>[
                  XFile(
                    downloadedImage.file.path,
                    mimeType: downloadedImage.mimeType,
                  ),
                ]
              : null,
          sharePositionOrigin: sharePositionOrigin,
        ),
      );
    } finally {
      await _deleteFileQuietly(downloadedImage?.file);
    }
  }

  Future<({File file, String mimeType})?> _tryDownloadTempImage(
    String? rawUrl,
  ) async {
    final String trimmedUrl = rawUrl?.trim() ?? '';
    if (trimmedUrl.isEmpty) {
      return null;
    }

    final Uri? uri = Uri.tryParse(trimmedUrl);
    if (uri == null ||
        !(uri.isScheme('http') || uri.isScheme('https')) ||
        uri.host.isEmpty) {
      return null;
    }

    File? tempFile;
    try {
      final Response<List<int>> response = await _dio.getUri<List<int>>(
        uri,
        options: Options(
          responseType: ResponseType.bytes,
          headers: const <String, dynamic>{'Accept': 'image/*'},
        ),
      );

      final List<int>? rawBytes = response.data;
      if (rawBytes == null ||
          rawBytes.isEmpty ||
          rawBytes.length > _maxShareImageBytes) {
        return null;
      }

      final ({String ext, String mimeType})? format = _resolveImageFormat(
        contentTypeHeader: response.headers.value(Headers.contentTypeHeader),
        uri: uri,
      );
      if (format == null) {
        return null;
      }

      final Directory tempDir = await _tempDirectoryProvider();
      final String fileName =
          'wanderstay_share_${DateTime.now().microsecondsSinceEpoch}.${format.ext}';
      tempFile = File(p.join(tempDir.path, fileName));
      await tempFile.writeAsBytes(
        Uint8List.fromList(rawBytes),
        flush: true,
      );
      return (file: tempFile, mimeType: format.mimeType);
    } catch (_) {
      await _deleteFileQuietly(tempFile);
      return null;
    }
  }

  ({String ext, String mimeType})? _resolveImageFormat({
    required String? contentTypeHeader,
    required Uri uri,
  }) {
    final String mediaType =
        (contentTypeHeader ?? '').split(';').first.trim().toLowerCase();
    if (mediaType.isNotEmpty) {
      final ({String ext, String mimeType})? known =
          _mimeTypeFormats[mediaType];
      if (known != null) {
        return known;
      }
      if (!mediaType.startsWith('image/')) {
        return null;
      }
    }

    final String urlExt = p.extension(uri.path).toLowerCase();
    return switch (urlExt) {
      '.png' => (ext: 'png', mimeType: 'image/png'),
      '.webp' => (ext: 'webp', mimeType: 'image/webp'),
      '.gif' => (ext: 'gif', mimeType: 'image/gif'),
      _ => (ext: 'jpg', mimeType: 'image/jpeg'),
    };
  }

  Future<void> _deleteFileQuietly(File? file) async {
    if (file == null) {
      return;
    }
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup of OS temp directory file.
    }
  }
}
