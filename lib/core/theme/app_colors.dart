import 'package:flutter/material.dart';

/// Centralized color system for WanderStay.
///
/// All colors are defined as named constants here.
/// No color should ever be hardcoded anywhere else in the codebase.
/// Supports full light/dark mode theming.
class AppColors {
  // ── Light Theme Colors ──────────────────────────────────────────────────
  static const Color primaryLight = Color(0xFF745B00);
  static const Color primaryContainerLight = Color(0xFFF2C200);
  static const Color onPrimaryLight = Color(0xFFFFFFFF);
  static const Color backgroundLight = Color(0xFFFAF9F6);
  static const Color surfaceLight = Color(0xFFFAF9F6);
  static const Color surfaceContainerLight = Color(0xFFEFEEEB);
  static const Color onSurfaceLight = Color(0xFF1A1C1A);
  static const Color onSurfaceVariantLight = Color(0xFF4E4632);
  static const Color secondaryLight = Color(0xFF5D5E61);
  static const Color outlineLight = Color(0xFF807660);
  static const Color outlineVariantLight = Color(0xFFD1C5AB);
  static const Color tertiaryLight = Color(0xFF006780);
  static const Color tertiaryContainerLight = Color(0xFF58D6FF);
  static const Color glassBgLight = Color(
    0x80FFFFFF,
  ); // rgba(255, 255, 255, 0.5)
  static const Color glassBorderLight = Color(0x33FFFFFF);

  // ── Dark Theme Colors ───────────────────────────────────────────────────
  static const Color primaryDark = Color(0xFFFFE190);
  static const Color primaryContainerDark = Color(0xFFF2C200);
  static const Color onPrimaryDark = Color(0xFF3D2F00);
  static const Color backgroundDark = Color(0xFF131313);
  static const Color surfaceDark = Color(0xFF131313);
  static const Color onSurfaceDark = Color(0xFFE5E2E1);
  static const Color onSurfaceVariantDark = Color(0xFFD1C5AB);
  static const Color secondaryDark = Color(0xFF57D5FE);
  static const Color outlineDark = Color(0xFF9A9078);
  static const Color outlineVariantDark = Color(0xFF4E4632);
  static const Color tertiaryDark = Color(0xFFFFE290);
  static const Color glassBgDark = Color(0x601A1C1E); // rgba(26, 28, 30, 0.38)
  static const Color glassBorderDark = Color(0x1AFFFFFF); // #FFFFFF1A

  // Custom Gradient/Ambient Colors
  static const Color midnightBlue = Color(0xFF0A0E17);
  static const Color charcoalBlack = Color(0xFF121212);
  static const Color deepObsidian = Color(0xFF171717);
  static const Color mutedMetallic = Color(0xFFA3A3A3);
  static const Color onSecondaryFixed = Color(0xFF1A1C1E);
  static const Color secondaryFixedDim = Color(0xFFC6C6C9);
  static const Color surfaceContainerLowest = Color(0xFF0E0E0E);

  // Deprecated/Legacy colors preserved for Onboarding compatibility
  static const Color neutral = Color(0xFF49454F);
  static const Color onboardingLight = Color(0xFFFFD040);

  // ── Status / Feedback Colors ──────────────────────────────────────────────
  static const Color lightSuccess = Color(0xFF10B981);
  static const Color darkSuccess = Color(0xFF059669);
  static const Color lightError = Color(0xFFEF4444);
  static const Color darkError = Color(0xFFAE2C2C);
  static const Color lightWarning = Color(0xFFF59E0B);
  static const Color darkWarning = Color(0xFFD97706);
  static const Color info = Color(0xFF3B82F6);

  // Bottom Sheet Custom Colors
  static const Color bottomSheetBgLight = Color(0XFFF5F5F5);
  static const Color bottomSheetBgDark = Color(0xFF131313);
  static const Color bottomSheetCardLight = Color(0xFFFFFFFF);
  static const Color bottomSheetCardDark = Color(0xFF232323);

  // Authentication Background Gradients
  static const LinearGradient lightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFFDF0), // mesh-start
      Color(0xFFFFF9D4), // mesh-mid
      Color(0xFFFFFFFF), // mesh-end
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [midnightBlue, charcoalBlack],
  );
}
