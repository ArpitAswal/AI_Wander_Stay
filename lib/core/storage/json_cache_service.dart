import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Immutable envelope returned when reading a cached RapidAPI JSON response.
class JsonCacheEntry {
  /// Creates a [JsonCacheEntry].
  const JsonCacheEntry({
    required this.savedAt,
    required this.payload,
  });

  /// UTC timestamp recording when the API response was saved to disk.
  final DateTime savedAt;

  /// Raw JSON payload (`Map<String, dynamic>` or `List<dynamic>`) saved from API.
  final Object? payload;
}

/// Manages app-private sandboxed `.json` cache files (`path_provider`) so
/// RapidAPI responses can be reused cleanly when `useCache == true` and
/// bypassed when `useCache == false` (without exposing files to device File Manager).
class JsonCacheService {
  /// Creates a [JsonCacheService] with an optional [directoryProvider] for tests.
  JsonCacheService({
    Future<Directory> Function()? directoryProvider,
  }) : _directoryProvider = directoryProvider ?? getApplicationCacheDirectory;

  final Future<Directory> Function() _directoryProvider;

  static const String _cacheSubdir = 'api_json_cache';

  Future<Directory> _resolveCacheDir() async {
    final Directory root = await _directoryProvider();
    final Directory dir = Directory(p.join(root.path, _cacheSubdir));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  File _fileForKey(Directory dir, String cacheKey) {
    // Sanitize key into a filesystem-safe filename.
    final String safe = cacheKey.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    return File(p.join(dir.path, '$safe.json'));
  }

  /// Reads the cached JSON envelope for [cacheKey], returning `null` if absent
  /// or unreadable/corrupted.
  Future<JsonCacheEntry?> read(String cacheKey) async {
    try {
      final Directory dir = await _resolveCacheDir();
      final File file = _fileForKey(dir, cacheKey);
      if (!await file.exists()) return null;

      final String raw = await file.readAsString();
      if (raw.trim().isEmpty) return null;

      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;

      final int? savedAtMs = decoded['savedAtMs'] as int?;
      if (savedAtMs == null) return null;

      return JsonCacheEntry(
        savedAt: DateTime.fromMillisecondsSinceEpoch(savedAtMs, isUtc: true),
        payload: decoded['payload'],
      );
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[JsonCacheService] Cache read warning ($cacheKey): $error');
      }
      return null;
    }
  }

  /// Writes [payload] as JSON for [cacheKey] and returns the UTC save timestamp.
  Future<DateTime> write(String cacheKey, Object? payload) async {
    final DateTime now = DateTime.now().toUtc();
    try {
      final Directory dir = await _resolveCacheDir();
      final File file = _fileForKey(dir, cacheKey);
      final String encoded = jsonEncode(<String, dynamic>{
        'savedAtMs': now.millisecondsSinceEpoch,
        'payload': payload,
      });
      await file.writeAsString(encoded, flush: true);
    } catch (error) {
      if (kDebugMode) {
        debugPrint(
            '[JsonCacheService] Cache write warning ($cacheKey): $error');
      }
    }
    return now;
  }

  /// Removes a single cached JSON file matching [cacheKey].
  Future<void> remove(String cacheKey) async {
    try {
      final Directory dir = await _resolveCacheDir();
      final File file = _fileForKey(dir, cacheKey);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  /// Deletes all `.json` cache files whose filename starts with [prefix].
  Future<void> clearNamespace(String prefix) async {
    try {
      final Directory dir = await _resolveCacheDir();
      if (!await dir.exists()) return;
      final String safePrefix =
          prefix.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      await for (final FileSystemEntity entity in dir.list()) {
        if (entity is File && p.basename(entity.path).startsWith(safePrefix)) {
          await entity.delete();
        }
      }
    } catch (_) {}
  }
}
