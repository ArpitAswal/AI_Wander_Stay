import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wanderstay/core/storage/json_cache_service.dart';

void main() {
  late Directory tempDir;
  late JsonCacheService cache;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('wander_stay_cache_test_');
    cache = JsonCacheService(directoryProvider: () async => tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('JsonCacheService', () {
    test('writes, reads, and clears JSON entries safely', () async {
      expect(await cache.read('explore_destinations'), isNull);

      final Map<String, dynamic> samplePayload = <String, dynamic>{
        'status': true,
        'data': <String>['Mumbai', 'Goa'],
      };
      await cache.write('explore_destinations', samplePayload);

      final JsonCacheEntry? loaded = await cache.read('explore_destinations');
      expect(loaded, isNotNull);
      expect(loaded!.payload, samplePayload);

      await cache.write('other_key', <String, dynamic>{'x': 1});
      await cache.clearNamespace('explore_');

      expect(await cache.read('explore_destinations'), isNull);
      expect(await cache.read('other_key'), isNotNull);
    });
  });
}
