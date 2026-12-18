import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/settings/app_settings_state.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';

/// App-wide singleton [Cubit] coordinating device-level theme mode and locale
/// overrides without requiring `BuildContext`.
///
/// Initial values are hydrated synchronously from [PreferencesService] before
/// `runApp` so the first rendered frame matches saved preferences cleanly.
class AppSettingsCubit extends Cubit<AppSettingsState> {
  /// Creates an [AppSettingsCubit] seeded synchronously from [_preferencesService].
  AppSettingsCubit(this._preferencesService)
      : super(_initialState(_preferencesService));

  final PreferencesService _preferencesService;

  static AppSettingsState _initialState(PreferencesService prefs) {
    final ThemeMode themeMode = switch (prefs.themeModeCode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final String? savedLocale = prefs.localeCode;
    return AppSettingsState(
      themeMode: themeMode,
      locale: savedLocale == null ? null : Locale(savedLocale),
      currencyCode: prefs.currencyCode,
    );
  }

  /// Applies [mode] immediately for this session and persists it asynchronously.
  ///
  /// Storage write failures are logged without reverting UI state so users are
  /// never blocked by transient device storage issues.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == state.themeMode) return;
    emit(state.copyWith(themeMode: mode));

    final String encoded = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    try {
      final bool saved = await _preferencesService.setThemeModeCode(encoded);
      if (!saved) {
        _logPersistFailure('theme_mode');
      }
    } catch (error) {
      _logPersistFailure('theme_mode', error);
    }
  }

  /// Applies [locale] (`null` = follow device locale) immediately and persists
  /// it asynchronously.
  Future<void> setLocale(Locale? locale) async {
    final Locale? normalized = switch (locale?.languageCode) {
      'en' => const Locale('en'),
      'hi' => const Locale('hi'),
      _ => null,
    };
    if (normalized?.languageCode == state.locale?.languageCode) return;

    emit(
      state.copyWith(
        locale: normalized,
        clearLocale: normalized == null,
      ),
    );

    try {
      final bool saved =
          await _preferencesService.setLocaleCode(normalized?.languageCode);
      if (!saved) {
        _logPersistFailure('locale');
      }
    } catch (error) {
      _logPersistFailure('locale', error);
    }
  }

  /// Applies [currencyCode] (`null` = auto from locale/region) immediately and
  /// persists it asynchronously.
  Future<void> setCurrencyCode(String? currencyCode) async {
    final String? normalized = switch (currencyCode?.trim().toUpperCase()) {
      'INR' => 'INR',
      'USD' => 'USD',
      'AED' => 'AED',
      _ => null,
    };
    if (normalized == state.currencyCode) return;

    emit(
      state.copyWith(
        currencyCode: normalized,
        clearCurrencyCode: normalized == null,
      ),
    );

    try {
      final bool saved = await _preferencesService.setCurrencyCode(normalized);
      if (!saved) {
        _logPersistFailure('currency');
      }
    } catch (error) {
      _logPersistFailure('currency', error);
    }
  }

  void _logPersistFailure(String key, [Object? error]) {
    if (!kDebugMode) return;
    debugPrint(
      '[AppSettingsCubit] Failed to persist $key'
      '${error == null ? '' : ': $error'}',
    );
  }
}
