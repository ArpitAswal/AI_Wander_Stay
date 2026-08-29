import 'package:flutter/material.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';
import 'package:wander_stay/core/theme/app_text_styles.dart';

import 'app_colors.dart';

/// Centralized theme system for WanderStay.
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
      scaffoldBackgroundColor: AppColors.backgroundLight,
      fontFamily: 'Jakarta',
      textTheme: AppTextStyles.lightTextTheme,

      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryLight,
        primaryContainer: AppColors.primaryContainerLight,
        onPrimary: AppColors.onPrimaryLight,
        surface: AppColors.surfaceLight,
        onSurface: AppColors.onSurfaceLight,
        onSurfaceVariant: AppColors.onSurfaceVariantLight,
        secondary: AppColors.secondaryLight,
        outline: AppColors.outlineLight,
        outlineVariant: AppColors.outlineVariantLight,
        tertiary: AppColors.tertiaryLight,
        tertiaryContainer: AppColors.tertiaryContainerLight,
        error: AppColors.lightError,
      ),

      // Icon Light Theme
      iconTheme: IconThemeData(
        color: AppColors.primaryLight,
        size: context.isDark
            ? context.textTheme.headlineMedium?.fontSize
            : context.textTheme.titleLarge?.fontSize,
      ),
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryContainerLight,
          foregroundColor:
              AppColors.onSecondaryFixed, // text-on-secondary-fixed
          elevation: 0,
          minimumSize: const Size(64, 32),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28), // Fully rounded / pill
          ),
          textStyle: const TextStyle(
            fontFamily: 'Jakarta',
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.onSurfaceLight,
          backgroundColor: Colors.white,
          side: BorderSide(
            color: AppColors.outlineVariantLight.withValues(
              alpha: 0.5,
            ), // border-outline-variant/50
            width: 1.0,
          ),
          elevation: 0,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Jakarta',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Text Field InputDecoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(
          alpha: 0.7,
        ), // bg-white/70 (0.7 opacity)
        hintStyle: const TextStyle(
          color: AppColors
              .secondaryFixedDim, // placeholder text-secondary-fixed-dim
          fontFamily: 'Jakarta',
          fontSize: 14,
        ),
        labelStyle: const TextStyle(
          color: AppColors.onSurfaceVariantLight,
          fontFamily: 'Jakarta',
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        prefixIconColor: AppColors.secondaryLight,
        suffixIconColor: AppColors.secondaryLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppColors.outlineVariantLight.withValues(
              alpha: 0.5,
            ), // border border-outline-variant/50
            width: 1.0,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppColors.outlineVariantLight.withValues(alpha: 0.5),
            width: 1.0,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.primaryContainerLight, // primaryContainer
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lightError, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lightError, width: 1.5),
        ),
      ),
    );
  }

  // ── Dark Theme ───────────────────────────────────────────────────────────
  static ThemeData getDarkTheme(BuildContext context) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      fontFamily: 'Jakarta',
      textTheme: AppTextStyles.darkTextTheme,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryDark,
        primaryContainer: AppColors.primaryContainerDark,
        onPrimary: AppColors.onPrimaryDark,
        surface: AppColors.surfaceDark,
        onSurface: AppColors.onSurfaceDark,
        onSurfaceVariant: AppColors.onSurfaceVariantDark,
        secondary: AppColors.secondaryDark,
        outline: AppColors.outlineDark,
        outlineVariant: AppColors.outlineVariantDark,
        tertiary: AppColors.tertiaryDark,
        error: AppColors.darkError,
      ),

      // Icon Light Theme
      iconTheme: IconThemeData(
        color: AppColors.primaryDark,
        size: context.isDark
            ? context.textTheme.headlineMedium?.fontSize
            : context.textTheme.titleLarge?.fontSize,
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryContainerDark,
          foregroundColor: AppColors.deepObsidian, // text-deep-obsidian
          elevation: 0,
          minimumSize: const Size(64, 32),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28), // Fully rounded / pill
          ),
          alignment: Alignment.center,
          textStyle: const TextStyle(
            fontFamily: 'Jakarta',
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.onSurfaceDark,
          backgroundColor:
              AppColors.surfaceContainerLowest, // bg-surface-container-lowest
          side: const BorderSide(
            color: AppColors.glassBorderDark, // glass-border
            width: 1.0,
          ),
          elevation: 0,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Jakarta',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Text Field InputDecoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor:
            AppColors.surfaceContainerLowest, // bg-surface-container-lowest
        hintStyle: TextStyle(
          color: AppColors.mutedMetallic.withValues(
            alpha: 0.5,
          ), // placeholder text-muted-metallic/50
          fontFamily: 'Jakarta',
          fontSize: 14,
        ),
        labelStyle: const TextStyle(
          color: AppColors.onSurfaceVariantDark,
          fontFamily: 'Jakarta',
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        prefixIconColor: AppColors.mutedMetallic,
        suffixIconColor: AppColors.mutedMetallic,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppColors.mutedMetallic.withValues(
              alpha: 0.5,
            ), // border-muted-metallic/50
            width: 1.0,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppColors.mutedMetallic.withValues(alpha: 0.5),
            width: 1.0,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.primaryContainerDark,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkError, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkError, width: 1.5),
        ),
      ),
    );
  }
}
