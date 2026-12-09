import 'package:flutter/material.dart';

/// Material 3 color palette for WanderStay.
///
/// Defines complete Light and Dark [ColorScheme] configurations (all 46 M3
/// color roles plus `brightness`) consumed by `AppTheme.light` and
/// `AppTheme.dark` in `lib/core/theme/app_theme.dart`.
///
/// Translucent glassmorphism tokens are intentionally kept separate in
/// `AppGlassTheme` (`lib/core/extensions/app_glass_theme.dart`) so this class
/// strictly models opaque Material 3 semantic color roles.
abstract final class AppColors {
  /// Light mode Material 3 [ColorScheme] built on burnished gold (`primary`),
  /// coastal teal (`tertiary`), and cool-alabaster neutral surfaces so frosted
  /// glass overlays remain crisp without yellowing.
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,

    // Primary: primary CTAs ("Book now"), links, focused inputs, and active text.
    primary: Color(0xFF7D5700),
    onPrimary: Color(0xFFFFFFFF),
    // Primary container: FABs, prominent brand accents, and gold highlights.
    primaryContainer: Color(0xFFF2C200),
    onPrimaryContainer: Color(0xFF241A00),
    // Primary fixed: brand-locked signature gold unchanged across Light/Dark,
    // used for price badges and featured stay tags over property photography.
    primaryFixed: Color(0xFFF2C200),
    primaryFixedDim: Color(0xFFD9AD00),
    onPrimaryFixed: Color(0xFF241A00),
    onPrimaryFixedVariant: Color(0xFF4D3B00),

    // Secondary: less prominent accents, tonal buttons, selected filter chips,
    // and active bottom navigation pill indicators.
    secondary: Color(0xFF6A5D2E),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFBE7A1),
    onSecondaryContainer: Color(0xFF241A00),
    secondaryFixed: Color(0xFFF1E2B3),
    secondaryFixedDim: Color(0xFFD6C69A),
    onSecondaryFixed: Color(0xFF241A00),
    onSecondaryFixedVariant: Color(0xFF4F4420),

    // Tertiary: coastal teal balancing warm gold; used for amenity chips
    // ("Sea view"), rating stars, and hospitality highlights.
    tertiary: Color(0xFF006A6A),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFF9FF2F0),
    onTertiaryContainer: Color(0xFF002020),
    tertiaryFixed: Color(0xFF9FF2F0),
    tertiaryFixedDim: Color(0xFF83D6D4),
    onTertiaryFixed: Color(0xFF002020),
    onTertiaryFixedVariant: Color(0xFF004F4E),

    // Error: form validation errors, payment failure banners, and alert states.
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),

    // Neutral surfaces: page scaffolds, cards, sheets, and elevation hierarchy.
    surface: Color(0xFFF8FAFC),
    onSurface: Color(0xFF1A1C1E),
    surfaceDim: Color(0xFFD8DDE3),
    surfaceBright: Color(0xFFF8FAFC),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF3F6F9),
    surfaceContainer: Color(0xFFEDF1F5),
    surfaceContainerHigh: Color(0xFFE9EDF2),
    surfaceContainerHighest: Color(0xFFE6EBF0),

    // Supporting text, icons, input outlines, and card borders.
    onSurfaceVariant: Color(0xFF5A5F66),
    outline: Color(0xFF72777F),
    outlineVariant: Color(0xFFC9CED6),

    // Elevation drop shadows and modal/bottom-sheet backdrop scrims.
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),

    // Inverse roles: floating snackbars and high-contrast toast actions.
    inverseSurface: Color(0xFF2E3238),
    onInverseSurface: Color(0xFFEEF1F5),
    inversePrimary: Color(0xFFF2C200),
    surfaceTint: Color(0xFF7D5700),
  );

  /// Dark mode Material 3 [ColorScheme] built on warm champagne-gold (`primary`),
  /// muted deep-gold containers, and slate-obsidian surfaces for low-glare
  /// night browsing and clean dark frosted glass.
  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,

    // Primary: dark-mode gold CTAs, active links, and focused input borders.
    primary: Color(0xFFEBC35A),
    onPrimary: Color(0xFF3B2C00),
    // Dark primaryContainer uses a deep gold tone so FABs and filled containers
    // do not glare beside translucent dark glass panels.
    primaryContainer: Color(0xFF574400),
    onPrimaryContainer: Color(0xFFFFE082),
    // Primary fixed matches Light mode for consistent brand price/hero badges.
    primaryFixed: Color(0xFFF2C200),
    primaryFixedDim: Color(0xFFD9AD00),
    onPrimaryFixed: Color(0xFF241A00),
    onPrimaryFixedVariant: Color(0xFF4D3B00),

    // Secondary: soft champagne accents for chips, tonal actions, and nav pill.
    secondary: Color(0xFFD2C6A0),
    onSecondary: Color(0xFF373015),
    secondaryContainer: Color(0xFF4A4226),
    onSecondaryContainer: Color(0xFFF1E4B9),
    secondaryFixed: Color(0xFFF1E2B3),
    secondaryFixedDim: Color(0xFFD6C69A),
    onSecondaryFixed: Color(0xFF241A00),
    onSecondaryFixedVariant: Color(0xFF4F4420),

    // Tertiary: luminous coastal aqua for ratings, sea-view tags, and badges.
    tertiary: Color(0xFF7FD6D2),
    onTertiary: Color(0xFF00302F),
    tertiaryContainer: Color(0xFF004F4E),
    onTertiaryContainer: Color(0xFFA3F3F0),
    tertiaryFixed: Color(0xFF9FF2F0),
    tertiaryFixedDim: Color(0xFF83D6D4),
    onTertiaryFixed: Color(0xFF002020),
    onTertiaryFixedVariant: Color(0xFF004F4E),

    // Error: high-contrast coral/crimson roles for dark validation and banners.
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),

    // Neutral surfaces: deep obsidian-slate ladder for dark scaffolds and cards.
    surface: Color(0xFF0E1217),
    onSurface: Color(0xFFE2E6EC),
    surfaceDim: Color(0xFF0E1217),
    surfaceBright: Color(0xFF353B44),
    surfaceContainerLowest: Color(0xFF090C10),
    surfaceContainerLow: Color(0xFF151A20),
    surfaceContainer: Color(0xFF1B2028),
    surfaceContainerHigh: Color(0xFF20262E),
    surfaceContainerHighest: Color(0xFF272D36),

    // Supporting text, icons, input outlines, and card borders.
    onSurfaceVariant: Color(0xFFC2C7CF),
    outline: Color(0xFF8C9199),
    outlineVariant: Color(0xFF41474F),

    // Elevation drop shadows and modal/bottom-sheet backdrop scrims.
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),

    // Inverse roles: light snackbars and action buttons over dark screens.
    inverseSurface: Color(0xFFE2E6EC),
    onInverseSurface: Color(0xFF2A2F36),
    inversePrimary: Color(0xFF7D5700),
    surfaceTint: Color(0xFFEBC35A),
  );

  // ── Status / Feedback Colors ───────────────────────────────────────────────
  /// Emerald success fill for light-mode snackbars and toasts.
  static const Color lightSuccess = Color(0xFF10B981);

  /// Deep emerald success fill for dark-mode snackbars and toasts.
  static const Color darkSuccess = Color(0xFF059669);

  /// Crimson error fill for light-mode snackbars and toasts.
  static const Color lightError = Color(0xFFEF4444);

  /// Muted crimson error fill for dark-mode snackbars and toasts.
  static const Color darkError = Color(0xFFAE2C2C);

  /// Amber warning fill for light-mode snackbars and toasts.
  static const Color lightWarning = Color(0xFFF59E0B);

  /// Deep amber warning fill for dark-mode snackbars and toasts.
  static const Color darkWarning = Color(0xFFD97706);
}
