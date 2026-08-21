import 'package:flutter/material.dart';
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
  static const String _keyIsFirstRun = 'is_first_run';
  static const String _keyRememberMe = 'remember_me';
  static const String _keySecureEmail = 'secure_email';
  static const String _keySecurePassword = 'secure_password';
  static const String _keyAppThemeMode = 'app_theme_mode';
  static const String _keyAppLanguageCode = 'app_language_code';
  static const String _keyDefaultHomeSearchQuery = 'default_home_search_query';

  // Public methods to interact with SharedPreferences
  bool get isFirstRun => _prefs.getBool(_keyIsFirstRun) ?? true;

  Future<void> setFirstRunCompleted() async {
    await _prefs.setBool(_keyIsFirstRun, false);
  }

  // --- Null-aware Per-UID Flags ---

  /// Returns null if never synced on this device for this UID.
  bool? isEmailVerified(String uid) {
    return _prefs.getBool('email_verified_$uid');
  }

  Future<void> setEmailVerified(String uid, bool value) async {
    await _prefs.setBool('email_verified_$uid', value);
  }

  // --- Device-level Onboarding (Airbnb style) ---

  /// Retrieves whether this physical device has already completed the onboarding flow.
  ///
  /// Following a device-level onboarding strategy (Airbnb style), this setting is stored
  /// locally and applies globally to the device, independent of any authenticated user profile.
  bool get hasSeenOnboarding => _prefs.getBool('has_seen_onboarding') ?? false;

  /// Flags onboarding as completed on the current device to prevent it from displaying again.
  Future<void> setHasSeenOnboarding() async {
    await _prefs.setBool('has_seen_onboarding', true);
  }

  /// Retrieves the default query used to seed Home search requests.
  String? get defaultHomeSearchQuery =>
      _prefs.getString(_keyDefaultHomeSearchQuery);

  /// Persists the default query that Home should use when the search bar is empty.
  Future<void> setDefaultHomeSearchQuery(String query) async {
    await _prefs.setString(_keyDefaultHomeSearchQuery, query);
  }

  // --- Remember Me ---
  bool get isRememberMe => _prefs.getBool(_keyRememberMe) ?? false;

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

  // --- Theme Persistence ---
  ThemeMode getThemeMode() {
    final saved = _prefs.getString(_keyAppThemeMode);
    if (saved == 'dark') return ThemeMode.dark;
    return ThemeMode.light; // Defaults to light per plan
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(
      _keyAppThemeMode,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  // --- Localization Persistence ---
  String getLanguageCode() {
    return _prefs.getString(_keyAppLanguageCode) ?? 'en'; // Defaults to English
  }

  Future<void> setLanguageCode(String code) async {
    await _prefs.setString(_keyAppLanguageCode, code);
  }
}
