import 'package:flutter/material.dart';

/// Material 3 baseline typography tokens for WanderStay.
///
/// Implements the 15 official Material 3 type-scale roles from
/// https://m3.material.io/styles/typography/type-scale-tokens (`display*`,
/// `headline*`, `title*`, `body*`, `label*`) and exposes [textTheme] for
/// `AppTheme` (`lib/core/theme/app_theme.dart`).
///
/// By design, **neither `color` nor `fontFamily` is hardcoded** on individual
/// styles:
/// - `fontFamily` (`Jakarta`) is supplied globally by `ThemeData.fontFamily`.
/// - `color` is resolved dynamically from `ThemeData.colorScheme` / nearest
///   `DefaultTextStyle` (e.g., `onSurface` on cards, `onPrimary` in buttons,
///   or `onPhoto` over hero images).
abstract final class AppTextStyles {
  // ---------------------------------------------------------------------------
  // Display — reserved for short, high-impact hero numbers and landing titles.
  // ---------------------------------------------------------------------------

  /// Largest display scale (`57 / 64`, `-0.25` tracking, Regular `w400`).
  /// Used sparingly for splash/onboarding hero headlines.
  static const TextStyle displayLarge = TextStyle(
    fontSize: 57,
    height: 64 / 57,
    letterSpacing: -0.25,
    fontWeight: FontWeight.w400,
  );

  /// Medium display scale (`45 / 52`, `0.0` tracking, Regular `w400`).
  /// Used for featured destination banners and empty-state hero headings.
  static const TextStyle displayMedium = TextStyle(
    fontSize: 45,
    height: 52 / 45,
    letterSpacing: 0.0,
    fontWeight: FontWeight.w400,
  );

  /// Small display scale (`36 / 44`, `0.0` tracking, Regular `w400`).
  /// Used for primary screen headers such as "Explore" or booking totals.
  static const TextStyle displaySmall = TextStyle(
    fontSize: 36,
    height: 44 / 36,
    letterSpacing: 0.0,
    fontWeight: FontWeight.w400,
  );

  // ---------------------------------------------------------------------------
  // Headline — top-level section headers and property detail titles.
  // ---------------------------------------------------------------------------

  /// Large headline (`32 / 40`, `0.0` tracking, Regular `w400`).
  /// Used for primary page introductions and confirmation screens.
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 32,
    height: 40 / 32,
    letterSpacing: 0.0,
    fontWeight: FontWeight.w400,
  );

  /// Medium headline (`28 / 36`, `0.0` tracking, Regular `w400`).
  /// Used for property detail screen titles and major sheet headers.
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 28,
    height: 36 / 28,
    letterSpacing: 0.0,
    fontWeight: FontWeight.w400,
  );

  /// Small headline (`24 / 32`, `0.0` tracking, Regular `w400`).
  /// Used for section headings like "Stays near the coast" or "Popular events".
  static const TextStyle headlineSmall = TextStyle(
    fontSize: 24,
    height: 32 / 24,
    letterSpacing: 0.0,
    fontWeight: FontWeight.w400,
  );

  // ---------------------------------------------------------------------------
  // Title — medium-emphasis headers for app bars, cards, and dialogs.
  // ---------------------------------------------------------------------------

  /// Large title (`22 / 28`, `0.0` tracking, Regular `w400`).
  /// Used for `AppBar` titles, modal sheet headings, and dialog headers.
  static const TextStyle titleLarge = TextStyle(
    fontSize: 22,
    height: 28 / 22,
    letterSpacing: 0.0,
    fontWeight: FontWeight.w400,
  );

  /// Medium title (`16 / 24`, `0.15` tracking, Medium `w500`).
  /// Used for property card titles, list-tile headings, and filter group labels.
  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: 0.15,
    fontWeight: FontWeight.w500,
  );

  /// Small title (`14 / 20`, `0.1` tracking, Medium `w500`).
  /// Used for compact card subheaders, summary rows, and price breakdowns.
  static const TextStyle titleSmall = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w500,
  );

  // ---------------------------------------------------------------------------
  // Body — long-form reading copy, descriptions, and policies.
  // ---------------------------------------------------------------------------

  /// Large body (`16 / 24`, `0.5` tracking, Regular `w400`).
  /// Used for primary property descriptions, guest reviews, and input values.
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: 0.5,
    fontWeight: FontWeight.w400,
  );

  /// Medium body (`14 / 20`, `0.25` tracking, Regular `w400`).
  /// Default paragraph text for booking details, policies, and snackbars.
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0.25,
    fontWeight: FontWeight.w400,
  );

  /// Small body (`12 / 16`, `0.4` tracking, Regular `w400`).
  /// Used for metadata captions, helper text, timestamps, and disclaimers.
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.4,
    fontWeight: FontWeight.w400,
  );

  // ---------------------------------------------------------------------------
  // Label — UI chrome, buttons, chips, badges, and navigation destinations.
  // ---------------------------------------------------------------------------

  /// Large label (`14 / 20`, `0.1` tracking, Medium `w500`).
  /// Used inside Filled, Outlined, Tonal, and Text buttons and prominent tabs.
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w500,
  );

  /// Medium label (`12 / 16`, `0.5` tracking, Medium `w500`).
  /// Used for filter chips, amenity badges, ratings, and navigation bar labels.
  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.5,
    fontWeight: FontWeight.w500,
  );

  /// Small label (`11 / 16`, `0.5` tracking, Medium `w500`).
  /// Used for compact micro-badges, legal footnotes, and calendar day headers.
  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    height: 16 / 11,
    letterSpacing: 0.5,
    fontWeight: FontWeight.w500,
  );

  /// Combined Material 3 [TextTheme] wired into `AppTheme` (`ThemeData.textTheme`).
  ///
  /// Flutter automatically merges `ThemeData.fontFamily` and contextual
  /// `ColorScheme` foreground colors onto each style at runtime.
  static const TextTheme textTheme = TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}
