import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;

  LocalStorageService(
    this._prefs, [
    this._secureStorage = const FlutterSecureStorage(),
  ]); // Constructor injection

  // Private static constants for keys
  static const String _keyIsFirstRun =
      'is_first_run'; // for the app first time run
  static const String _keyHasSeenOnboarding =
      'has_seen_onboarding'; // for the user has already seen onboarding
  static const String _keyRememberMe = 'remember_me';
  static const String _keySecureEmail = 'secure_email';
  static const String _keySecurePassword = 'secure_password';

  // Public methods to interact with SharedPreferences
  bool get isFirstRun =>
      _prefs.getBool(_keyIsFirstRun) ?? true; // Default to true if not found

  // Set the first run flag to false
  Future<void> setFirstRunCompleted() async {
    await _prefs.setBool(_keyIsFirstRun, false);
  }

  bool get hasSeenOnboarding =>
      _prefs.getBool(_keyHasSeenOnboarding) ??
      false; // Default to false if not found

  // Set the has seen onboarding flag to true
  Future<void> setHasSeenOnboarding() async {
    await _prefs.setBool(_keyHasSeenOnboarding, true);
  }

  // Get remember me preference
  bool get isRememberMe => _prefs.getBool(_keyRememberMe) ?? false;

  // Set remember me preference
  Future<void> setRememberMe(bool value) async {
    await _prefs.setBool(_keyRememberMe, value);
  }

  // Save credentials securely
  Future<void> saveCredentials(String email, String password) async {
    await _secureStorage.write(key: _keySecureEmail, value: email);
    await _secureStorage.write(key: _keySecurePassword, value: password);
  }

  // Retrieve credentials securely. Returns a map with email and password if found.
  Future<Map<String, String>?> getCredentials() async {
    final email = await _secureStorage.read(key: _keySecureEmail);
    final password = await _secureStorage.read(key: _keySecurePassword);
    if (email != null && password != null) {
      return {'email': email, 'password': password};
    }
    return null;
  }

  // Clear credentials securely
  Future<void> clearCredentials() async {
    await _secureStorage.delete(key: _keySecureEmail);
    await _secureStorage.delete(key: _keySecurePassword);
  }
}
