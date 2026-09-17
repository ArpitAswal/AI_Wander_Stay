import 'package:flutter/material.dart';
import 'package:wander_stay/core/constants/app_dimens.dart';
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
      scaffoldBackgroundColor: AppColors.scaffoldBackgroundLight,
      fontFamily: 'Jakarta',
      textTheme: AppTextStyles.lightTextTheme,

      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryLight, // primary light brand color
        primaryContainer:
            AppColors.primaryContainerLight, // Common theme brand color
        onPrimary: AppColors
            .onPrimaryLight, // light color for widgets on top of primary
        surface: AppColors
            .surfaceLight, // For the BottomSheet/DialogBox background color
        surfaceContainer: AppColors
            .surfaceContainerLight, // For any Card/Container on the BottomSheet/DialogBox/Widget when color not define
        surfaceTint: AppColors
            .iconLightColor, // Icon color for the BottomSheet/DialogBox/FormField
        onSurface: AppColors
            .onSurfaceLight, // For the BottomSheet/DialogBox foreground (light) color and Text theme default colors
        onSurfaceVariant:
            AppColors.onSurfaceVariantLight, // For text variant theme color
        outline: AppColors
            .outlineLight, // For borders specially for text fields and divider
        error: AppColors.lightError, // For error or warning or remove texts
        secondary: AppColors.secondaryLight, // Common theme brand label color
        tertiary: AppColors
            .tertiaryLight, // Common text colors for both light and dark theme
      ),

      // Icon Light Theme
      iconTheme: IconThemeData(
        color: AppColors.primaryLight,
        size: context.isTablet
            ? context.textTheme.headlineMedium?.fontSize
            : context.textTheme.titleLarge?.fontSize,
      ),

      // Divider Light Theme color
      dividerColor: AppColors.outlineLight,

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryContainerLight,
          foregroundColor: AppColors.charcoalBlack,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28), // Fully rounded / pill
          ),
          textStyle: context.textTheme.labelMedium,
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.onSurfaceLight,
          backgroundColor: Colors.white,
          elevation: 0,
          alignment: AlignmentGeometry.center,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.outlineLight),
          ),
          textStyle: context.textTheme.labelMedium,
        ),
      ),

      // Text Field InputDecoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceContainerLight,
        hintStyle: const TextStyle(
          color: AppColors.onSurfaceVariantLight,
          fontFamily: 'Jakarta',
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        labelStyle: const TextStyle(
          color: AppColors.primaryLight,
          fontFamily: 'Jakarta',
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: AppDimens.fieldPadding,
        prefixIconColor: AppColors.primaryLight,
        suffixIconColor: AppColors.primaryLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.outlineLight, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.outlineLight, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primaryLight, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.lightError, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.lightError, width: 1.5),
        ),
      ),
    );
  }

  // ── Dark Theme ───────────────────────────────────────────────────────────
  static ThemeData getDarkTheme(BuildContext context) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.scaffoldBackgroundDark,
      fontFamily: 'Jakarta',
      textTheme: AppTextStyles.darkTextTheme,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryDark, // primary dark brand color
        primaryContainer:
            AppColors.primaryContainerDark, // Common theme brand color
        onPrimary:
            AppColors.onPrimaryDark, // dark color for widgets on top of primary
        surface: AppColors
            .surfaceDark, // For the BottomSheet/DialogBox background color
        surfaceContainer: AppColors
            .surfaceContainerDark, // For any Card/Container on the BottomSheet/DialogBox
        surfaceTint: AppColors
            .iconDarkColor, // Icon color for the BottomSheet/DialogBox/FormField
        onSurface: AppColors
            .onSurfaceDark, // For the BottomSheet/DialogBox foreground (light) color and Text default colors
        onSurfaceVariant:
            AppColors.onSurfaceVariantDark, // For text variant theme color
        outline: AppColors
            .outlineDark, // For borders specially for text fields and divider
        error: AppColors.darkError, // For error or warning or remove texts
        secondary: AppColors.secondaryDark, // Common theme brand label color
        tertiary: AppColors
            .tertiaryDark, // Common text colors for both light and dark theme
      ),

      // Icon Light Theme
      iconTheme: IconThemeData(
        color: AppColors.iconDarkColor,
        size: context.isTablet
            ? context.textTheme.headlineMedium?.fontSize
            : context.textTheme.titleLarge?.fontSize,
      ),

      // Divider Dark Theme color
      dividerColor: AppColors.outlineDark,

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryContainerDark,
          foregroundColor: AppColors.charcoalBlack,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28), // Fully rounded / pill
          ),
          alignment: AlignmentGeometry.center,
          textStyle: context.textTheme.labelMedium,
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.onSurfaceDark,
          backgroundColor: Colors.transparent,
          elevation: 0,
          alignment: AlignmentGeometry.center,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.outlineDark),
          ),
          textStyle: context.textTheme.labelMedium,
        ),
      ),

      // Text Field InputDecoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceContainerDark,
        hintStyle: const TextStyle(
          color: AppColors.onSurfaceVariantDark,
          fontFamily: 'Jakarta',
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        labelStyle: const TextStyle(
          color: AppColors.primaryDark,
          fontFamily: 'Jakarta',
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: AppDimens.fieldPadding,
        prefixIconColor: AppColors.primaryContainerDark,
        suffixIconColor: AppColors.primaryContainerDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.outlineDark, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.outlineDark, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primaryDark, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.darkError, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.darkError, width: 1.5),
        ),
      ),
    );
  }
}
