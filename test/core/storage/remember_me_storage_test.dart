import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/core/storage/secure_storage_service.dart';

class _MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  group('PreferencesService Remember Me', () {
    test('defaults rememberMe to false and normalizes rememberedEmail',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final PreferencesService prefs = await PreferencesService.init();

      expect(prefs.rememberMe, isFalse);
      expect(prefs.rememberedEmail, isNull);

      await prefs.setRememberMe(true);
      await prefs.setRememberedEmail('  Alex@Example.COM ');

      expect(prefs.rememberMe, isTrue);
      expect(prefs.rememberedEmail, 'alex@example.com');

      await prefs.setRememberedEmail(null);
      expect(prefs.rememberedEmail, isNull);
    });
  });

  group('SecureStorageService', () {
    test('reads, writes, and deletes remembered password cleanly', () async {
      final _MockFlutterSecureStorage mockStorage = _MockFlutterSecureStorage();
      final SecureStorageService service = SecureStorageService(mockStorage);

      when(() => mockStorage.write(key: 'remembered_password', value: 'p@ss'))
          .thenAnswer((_) async {});
      when(() => mockStorage.read(key: 'remembered_password'))
          .thenAnswer((_) async => 'p@ss');
      when(() => mockStorage.delete(key: 'remembered_password'))
          .thenAnswer((_) async {});

      await service.writeRememberedPassword('p@ss');
      expect(await service.readRememberedPassword(), 'p@ss');

      await service.writeRememberedPassword(null);
      verify(() => mockStorage.delete(key: 'remembered_password')).called(1);
    });
  });
}
