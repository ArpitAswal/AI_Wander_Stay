import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/auth/domain/rules/password_policy.dart';

/// Centralized app-wide text-field validators.
///
/// Consolidates validation logic across authentication, profile, search, and
/// booking flows while resolving localized messages via [AppLocalizations].
abstract final class AppValidators {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _phoneStripRegex = RegExp(r'[\s\-\(\)\+\.]');
  static final RegExp _phoneDigitsRegex = RegExp(r'^\d{7,15}$');

  /// Validates that [value] contains non-whitespace characters.
  static String? requiredField(String? value, {required String message}) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  /// Validates a user's full display name.
  static String? fullName(String? value, AppLocalizations l10n) {
    return requiredField(value, message: l10n.nameRequiredError);
  }

  /// Validates a required, syntactically valid email address.
  static String? email(String? value, AppLocalizations l10n) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return l10n.emailRequiredError;
    if (!_emailRegex.hasMatch(trimmed)) return l10n.emailInvalidError;
    return null;
  }

  /// Validates a required international/local phone number (`7–15` digits after
  /// stripping common separators such as spaces, dashes, and `+`).
  static String? phone(String? value, AppLocalizations l10n) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return l10n.phoneRequiredError;
    final String digitsOnly = trimmed.replaceAll(_phoneStripRegex, '');
    if (!_phoneDigitsRegex.hasMatch(digitsOnly)) {
      return l10n.phoneInvalidError;
    }
    return null;
  }

  static final RegExp _indianPhone10DigitsRegex = RegExp(r'^\d{10}$');

  /// Validates a required 10-digit Indian mobile number (without country code).
  static String? indianPhone10Digits(String? value, AppLocalizations l10n) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return l10n.phoneRequiredError;
    final String digitsOnly = trimmed.replaceAll(_phoneStripRegex, '');
    if (!_indianPhone10DigitsRegex.hasMatch(digitsOnly)) {
      return l10n.phoneInvalid10DigitsError;
    }
    return null;
  }

  static final RegExp _govtIdStripRegex = RegExp(r'[\s-]+');
  static final RegExp _govtIdValidRegex = RegExp(r'^[A-Za-z0-9]{6,20}$');
  static final RegExp _pinValidRegex = RegExp(r'^\d{4}$');

  /// Validates an official Government ID (Aadhaar, PAN, Passport, etc.)
  /// requiring 6 to 20 alphanumeric characters after stripping spaces/hyphens.
  static String? govtId(String? value, AppLocalizations l10n) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return l10n.govtIdRequiredError;
    final String normalized = trimmed.replaceAll(_govtIdStripRegex, '');
    if (!_govtIdValidRegex.hasMatch(normalized)) {
      return l10n.govtIdInvalidError;
    }
    return null;
  }

  /// Validates a required 4-digit property check-in verification PIN.
  static String? checkinPin(String? value, AppLocalizations l10n) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return l10n.checkinPinRequiredError;
    if (!_pinValidRegex.hasMatch(trimmed)) {
      return l10n.checkinPinInvalidError;
    }
    return null;
  }

  /// Validates a password input.
  ///
  /// Set [requirePolicy] to `true` (default) during account creation and password
  /// resets to enforce [PasswordPolicy], or `false` during sign-in to check
  /// only for non-empty input.
  static String? password(
    String? value,
    AppLocalizations l10n, {
    bool requirePolicy = true,
  }) {
    final String raw = value ?? '';
    if (!requirePolicy) {
      return raw.isEmpty ? l10n.passwordRequiredError : null;
    }
    if (!PasswordPolicy.evaluate(raw).isValid) {
      return l10n.passwordInvalidError;
    }
    return null;
  }
}
