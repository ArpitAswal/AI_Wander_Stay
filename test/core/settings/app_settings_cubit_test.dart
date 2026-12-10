import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wanderstay/core/settings/app_settings_cubit.dart';
import 'package:wanderstay/core/settings/app_settings_state.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';

class _ThrowingPreferencesService extends PreferencesService {
  _ThrowingPreferencesService(super.preferences);

  @override
  Future<bool> setThemeModeCode(String value) =>
      Future<bool>.error(Exception('disk full'));

  @override
  Future<bool> setLocaleCode(String? languageCode) =>
      Future<bool>.error(Exception('disk full'));
}

void main() {
  group('PreferencesService settings persistence & AppSettingsCubit', () {
    test('defaults to ThemeMode.system and null locale cleanly', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final PreferencesService prefs = await PreferencesService.init();
      final AppSettingsCubit cubit = AppSettingsCubit(prefs);
      addTearDown(cubit.close);

      expect(prefs.themeModeCode, 'system');
      expect(prefs.localeCode, isNull);
      expect(
        cubit.state,
        const AppSettingsState(themeMode: ThemeMode.system, locale: null),
      );
    });

    test('hydrates saved values synchronously and falls back safely on unknown',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'settings.theme_mode': 'dark',
        'settings.locale': 'hi',
      });
      final PreferencesService prefs = await PreferencesService.init();
      final AppSettingsCubit cubit = AppSettingsCubit(prefs);
      addTearDown(cubit.close);

      expect(cubit.state.themeMode, ThemeMode.dark);
      expect(cubit.state.locale, const Locale('hi'));

      SharedPreferences.setMockInitialValues(<String, Object>{
        'settings.theme_mode': 'sepia',
        'settings.locale': 'fr',
      });
      final PreferencesService invalidPrefs = await PreferencesService.init();
      final AppSettingsCubit fallbackCubit = AppSettingsCubit(invalidPrefs);
      addTearDown(fallbackCubit.close);

      expect(fallbackCubit.state.themeMode, ThemeMode.system);
      expect(fallbackCubit.state.locale, isNull);
    });

    test('setThemeMode and setLocale emit immediately and persist preferences',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final PreferencesService prefs = await PreferencesService.init();
      final AppSettingsCubit cubit = AppSettingsCubit(prefs);
      addTearDown(cubit.close);

      await cubit.setThemeMode(ThemeMode.light);
      expect(cubit.state.themeMode, ThemeMode.light);
      expect(prefs.themeModeCode, 'light');

      await cubit.setLocale(const Locale('hi'));
      expect(cubit.state.locale, const Locale('hi'));
      expect(prefs.localeCode, 'hi');

      // Setting Auto (null) removes explicit locale key.
      await cubit.setLocale(null);
      expect(cubit.state.locale, isNull);
      expect(prefs.localeCode, isNull);
    });

    test('retains in-memory settings cleanly when preference writes fail',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences raw = await SharedPreferences.getInstance();
      final AppSettingsCubit cubit =
          AppSettingsCubit(_ThrowingPreferencesService(raw));
      addTearDown(cubit.close);

      await cubit.setThemeMode(ThemeMode.dark);
      await cubit.setLocale(const Locale('en'));

      expect(cubit.state.themeMode, ThemeMode.dark);
      expect(cubit.state.locale, const Locale('en'));
    });
  });
}
