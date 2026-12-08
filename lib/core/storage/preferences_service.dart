import 'package:shared_preferences/shared_preferences.dart';

/// Device-local key-value persistence wrapper backed by [SharedPreferences].
///
/// Used strictly for non-sensitive flags and user preferences (such as
/// [isOnboardingCompleted]); auth sessions stay with Firebase Auth and API keys
/// stay in `SecureStorageService`.
class PreferencesService {
  /// Creates a [PreferencesService] backed by an initialized [SharedPreferences]
  /// instance.
  PreferencesService(this._preferences);

  static const String _onboardingCompletedKey = 'onboarding_completed';
  static const String _rememberMeKey = 'remember_me';
  static const String _rememberedEmailKey = 'remembered_email';

  final SharedPreferences _preferences;

  /// Creates and initializes a [PreferencesService] during app bootstrap so
  /// synchronous reads (such as `GoRouter.redirect`) are ready before `runApp`.
  static Future<PreferencesService> init() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  /// Synchronously reads whether the user has completed or skipped onboarding.
  ///
  /// Defaults to `false` on fresh install, after uninstall, or if unreadable.
  bool get isOnboardingCompleted {
    try {
      return _preferences.getBool(_onboardingCompletedKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Persists [value] for the onboarding completion flag.
  Future<bool> setOnboardingCompleted(bool value) =>
      _preferences.setBool(_onboardingCompletedKey, value);

  /// Whether the user opted in to remembering their sign-in credentials.
  bool get rememberMe {
    try {
      return _preferences.getBool(_rememberMeKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Persists [value] for the "Remember me" toggle.
  Future<bool> setRememberMe(bool value) =>
      _preferences.setBool(_rememberMeKey, value);

  /// Saved lowercase email address from the last "Remember me" login, or `null`.
  String? get rememberedEmail {
    try {
      final String? value = _preferences.getString(_rememberedEmailKey);
      return (value == null || value.isEmpty) ? null : value;
    } catch (_) {
      return null;
    }
  }

  /// Persists or clears the remembered email address.
  Future<bool> setRememberedEmail(String? value) {
    final String normalized = value?.trim().toLowerCase() ?? '';
    if (normalized.isEmpty) {
      return _preferences.remove(_rememberedEmailKey);
    }
    return _preferences.setString(_rememberedEmailKey, normalized);
  }
}
