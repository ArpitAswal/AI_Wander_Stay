import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/auth/domain/rules/password_policy.dart';

/// Centralized app-wide text-field validators.
///
/// Consolidates validation logic across authentication, profile, search, and
/// booking flows while resolving localized messages via [AppLocalizations].
abstract final class AppValidators {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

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
