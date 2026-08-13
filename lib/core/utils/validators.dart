import 'package:wander_stay/core/constants/app_constants.dart';

import '../localization/app_locale.dart';

/// Form input validation utility functions returning localized error message keys.
class Validators {
  /// Validates an email input string.
  /// Returns a localized error key string from [AppLocale] if invalid, or null if valid.
  static String? validateEmail(String? email) {
    // Check if the email string is null or empty after trimming whitespace
    if (email == null || email.trim().isEmpty) {
      // Return localization key for empty email
      return AppLocale.emailRequired;
    }

    // Standard strict RFC-compliant email regex pattern
    final emailRegex = RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
    );

    // Match the trimmed email against the regex pattern
    if (!emailRegex.hasMatch(email.trim())) {
      // Return localization key for invalid email format
      return AppLocale.invalidEmailFormat;
    }

    // Email is valid
    return null;
  }

  /// Validates a password input string.
  /// Returns a localized error key string from [AppLocale] if invalid, or null if valid.
  static String? validatePassword(String? password) {
    // Check if password string is null or completely empty
    if (password == null || password.isEmpty) {
      // Return localization key for required password field
      return AppLocale.passwordRequired;
    }

    // Enforce minimum password length of 6 characters
    if (password.length < AppConstants.MaxPasswordLength) {
      // Return localization key for short password
      return AppLocale.passwordTooShort;
    }

    // Password is valid
    return null;
  }

  /// Validates a confirmation password input against the original password.
  /// Returns a localized error key string from [AppLocale] if invalid, or null if valid.
  static String? validateConfirmPassword(
    String? password,
    String? confirmPassword,
  ) {
    // Check if confirm password string is null or empty
    if (confirmPassword == null || confirmPassword.isEmpty) {
      // Return localization key for required confirm password field
      return AppLocale.confirmPasswordRequired;
    }

    // Compare the confirmation password with the original password
    if (password != confirmPassword) {
      // Return localization key for mismatched passwords
      return AppLocale.passwordsDoNotMatch;
    }

    // Passwords match
    return null;
  }

  /// Validates a full name input string.
  /// Returns a localized error key string from [AppLocale] if invalid, or null if valid.
  static String? validateName(String? name) {
    // Check if the name string is null or empty after trimming
    if (name == null || name.trim().isEmpty) {
      // Return localization key for required name field
      return AppLocale.nameRequired;
    }

    // Name is valid
    return null;
  }
}
