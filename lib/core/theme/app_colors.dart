import 'package:flutter/material.dart';

/// Centralized color system for AI Voice Genie.
///
/// All colors are defined as named constants here.
/// No color should ever be hardcoded anywhere else in the codebase.
/// Supports full light/dark mode theming.
class AppColors {
  // Primary Color
  static const Color primaryLight = Color(0xfff2c200);
  static const Color primaryDark = Color(0xffdbb200);

  // Secondary Color
  static const Color secondaryLight = Color(0xff1a1c1e);
  static const Color secondaryDark = Color(0xff42474e);

  // Tertiary Color
  static const Color tertiaryLight = Color(0xffffffff);
  static const Color tertiaryDark = Color(0xff58d6ff);

  // Neutral Color
  static const Color neutral = Color(0xff49454F);

  // Onboarding Colors
  static const Color onboardingLight = Color(0xffffd040);

  static const Color scaffoldLight = Color(0xffffffff);
  static const Color scaffoldDark = Color(0xff171717);
}
