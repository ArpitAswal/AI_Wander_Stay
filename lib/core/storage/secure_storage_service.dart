import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted key-value persistence wrapper backed by [FlutterSecureStorage]
/// (Android Keystore / iOS Keychain).
///
/// Used exclusively for sensitive credentials, API secrets, and remembered
/// sign-in passwords that must never touch `SharedPreferences`.
class SecureStorageService {
  /// Creates a [SecureStorageService], optionally accepting a custom
  /// [FlutterSecureStorage] instance for testing.
  SecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _rememberedPasswordKey = 'remembered_password';

  final FlutterSecureStorage _storage;

  /// Reads an encrypted string value for [key], returning `null` if missing or
  /// unreadable.
  Future<String?> readString(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      return null;
    }
  }

  /// Writes or deletes an encrypted string [value] for [key].
  Future<void> writeString(String key, String? value) async {
    try {
      if (value == null || value.isEmpty) {
        await _storage.delete(key: key);
      } else {
        await _storage.write(key: key, value: value);
      }
    } catch (_) {
      // Fail gracefully on locked/unavailable platform keychains.
    }
  }

  /// Removes a single encrypted key.
  Future<void> deleteKey(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (_) {
      // Ignore storage deletion failures cleanly.
    }
  }

  /// Clears all encrypted entries owned by [SecureStorageService].
  Future<void> deleteAll() async {
    try {
      await _storage.deleteAll();
    } catch (_) {
      // Ignore storage clear failures cleanly.
    }
  }

  /// Reads the remembered sign-in password stored when "Remember me" is enabled.
  Future<String?> readRememberedPassword() =>
      readString(_rememberedPasswordKey);

  /// Stores or clears the remembered sign-in password securely.
  Future<void> writeRememberedPassword(String? password) =>
      writeString(_rememberedPasswordKey, password);
}
