import 'package:flutter/material.dart';
import 'package:wander_stay/core/theme/app_text_styles.dart';

import 'app_colors.dart';

/// Centralized theme system for AI Voice Genie.
///
/// All theme configuration lives here.
/// Both light and dark themes are fully defined.
/// Never reference colors or text styles directly in widgets — use theme.
class AppTheme {
  // ── Light Theme ───────────────────────────────────────────────────────────
  static ThemeData getLightTheme(BuildContext context) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      scaffoldBackgroundColor: AppColors.scaffoldLight,

      // Color scheme
      colorScheme: const ColorScheme.light(),

      fontFamily: 'Jakarta',

      textTheme: AppTextStyles.lightTextTheme,
    );
  }

  // ── Dark Theme ───────────────────────────────────────────────────────────
  static ThemeData getDarkTheme(BuildContext context) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      scaffoldBackgroundColor: AppColors.scaffoldDark,
      // Color scheme
      colorScheme: const ColorScheme.dark(),

      fontFamily: 'Jakarta',
      textTheme: AppTextStyles.darkTextTheme,
    );
  }
}
