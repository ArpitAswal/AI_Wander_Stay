import 'package:flutter/material.dart';

/// Centralized color system for AI Voice Genie.
///
/// All colors are defined as named constants here.
/// No color should ever be hardcoded anywhere else in the codebase.
/// Supports full light/dark mode theming.
class AppColors {
  // Primary Color
  static const Color primaryLight = Color(0XFFf2c200);
  static const Color primaryDark = Color(0XFFdbb200);

  // Secondary Color
  static const Color secondaryLight = Color(0XFF1a1c1e);
  static const Color secondaryDark = Color(0XFF42474e);

  // Tertiary Color
  static const Color tertiaryLight = Color(0XFFe8f0fe);
  static const Color tertiaryDark = Color(0XFF58d6ff);

  // Neutral Color
  static const Color neutralLight = Color(0XFF75777a);
  static const Color neutralDark = Color(0XFF7d7668);
}
