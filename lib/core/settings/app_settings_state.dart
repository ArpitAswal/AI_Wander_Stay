import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Immutable app-wide presentation settings managed by `AppSettingsCubit`.
///
/// Settings are device-level (persisted in `PreferencesService`) and survive
/// account sign-out.
class AppSettingsState extends Equatable {
  /// Creates an [AppSettingsState] defaulting to system theme and system locale.
  const AppSettingsState({
    this.themeMode = ThemeMode.system,
    this.locale,
  });

  /// Active Material 3 theme mode (`system`, `light`, or `dark`).
  final ThemeMode themeMode;

  /// Explicit locale override (`Locale('en')` / `Locale('hi')`), or `null` to
  /// follow the device locale (`Auto`).
  final Locale? locale;

  /// Returns an updated immutable copy of these settings.
  AppSettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool clearLocale = false,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: clearLocale ? null : (locale ?? this.locale),
    );
  }

  @override
  List<Object?> get props => <Object?>[themeMode, locale];
}
