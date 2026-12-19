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
  static const String _themeModeKey = 'settings.theme_mode';
  static const String _localeKey = 'settings.locale';
  static const String _currencyCodeKey = 'settings.currency';
  static const String _recentSearchesKey = 'explore.recent_searches';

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

  /// Synchronously reads the saved theme preference (`'system'`, `'light'`, or
  /// `'dark'`), falling back to `'system'` for absent or unknown values.
  String get themeModeCode {
    try {
      final String? value = _preferences.getString(_themeModeKey);
      return switch (value) {
        'light' || 'dark' || 'system' => value!,
        _ => 'system',
      };
    } catch (_) {
      return 'system';
    }
  }

  /// Persists the theme mode preference (`'system'`, `'light'`, or `'dark'`).
  Future<bool> setThemeModeCode(String value) {
    final String normalized = switch (value) {
      'light' || 'dark' => value,
      _ => 'system',
    };
    return _preferences.setString(_themeModeKey, normalized);
  }

  /// Synchronously reads the saved app language code (`'en'` or `'hi'`), or
  /// `null` when set to follow the device locale (`Auto`).
  String? get localeCode {
    try {
      final String? value = _preferences.getString(_localeKey);
      return switch (value) {
        'en' || 'hi' => value,
        _ => null,
      };
    } catch (_) {
      return null;
    }
  }

  /// Persists a supported locale code (`'en'` or `'hi'`), or removes the key
  /// when `null` / unsupported (`Auto`).
  Future<bool> setLocaleCode(String? languageCode) {
    if (languageCode != 'en' && languageCode != 'hi') {
      return _preferences.remove(_localeKey);
    }
    return _preferences.setString(_localeKey, languageCode!);
  }

  /// Synchronously reads the saved ISO currency code (`'INR'`, `'USD'`, `'AED'`),
  /// or `null` when set to Auto (derived from device/app locale).
  String? get currencyCode {
    try {
      final String? value = _preferences.getString(_currencyCodeKey);
      return switch (value) {
        'INR' || 'USD' || 'AED' => value,
        _ => null,
      };
    } catch (_) {
      return null;
    }
  }

  /// Persists a supported currency code (`'INR'`, `'USD'`, `'AED'`), or removes
  /// the key when `null` / unsupported (`Auto`).
  Future<bool> setCurrencyCode(String? code) {
    if (code != 'INR' && code != 'USD' && code != 'AED') {
      return _preferences.remove(_currencyCodeKey);
    }
    return _preferences.setString(_currencyCodeKey, code!);
  }

  /// Synchronously reads serialized recent destination JSON strings.
  List<String> get recentSearches {
    try {
      return _preferences.getStringList(_recentSearchesKey) ?? const <String>[];
    } catch (_) {
      return const <String>[];
    }
  }

  /// Persists serialized recent destination JSON strings locally.
  Future<bool> setRecentSearches(List<String> entries) {
    return _preferences.setStringList(_recentSearchesKey, entries);
  }
}
