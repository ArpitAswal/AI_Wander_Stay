/// Immutable per-rule validation result produced by [PasswordPolicy].
final class PasswordEvaluation {
  /// Creates a [PasswordEvaluation] snapshot.
  const PasswordEvaluation({
    required this.hasMinLength,
    required this.hasLowercase,
    required this.hasUppercase,
    required this.hasDigit,
    required this.hasSpecialChar,
  });

  /// `true` when password meets [PasswordPolicy.minLength].
  final bool hasMinLength;

  /// `true` when password contains at least one `a-z` character.
  final bool hasLowercase;

  /// `true` when password contains at least one `A-Z` character.
  final bool hasUppercase;

  /// `true` when password contains at least one `0-9` digit.
  final bool hasDigit;

  /// `true` when password contains at least one non-alphanumeric symbol.
  final bool hasSpecialChar;

  /// `true` when every password rule is satisfied.
  bool get isValid =>
      hasMinLength &&
      hasLowercase &&
      hasUppercase &&
      hasDigit &&
      hasSpecialChar;
}

/// Password strength rules shared between `SignUpScreen`'s live checklist and
/// form validation.
abstract final class PasswordPolicy {
  /// Minimum required password length (one-line change to adjust policy).
  static const int minLength = 6;

  static final RegExp _lowercaseRegex = RegExp(r'[a-z]');
  static final RegExp _uppercaseRegex = RegExp(r'[A-Z]');
  static final RegExp _digitRegex = RegExp(r'[0-9]');
  static final RegExp _specialCharRegex = RegExp(r'[^a-zA-Z0-9\s]');

  /// Evaluates [password] against all policy rules.
  static PasswordEvaluation evaluate(String password) {
    return PasswordEvaluation(
      hasMinLength: password.length >= minLength,
      hasLowercase: _lowercaseRegex.hasMatch(password),
      hasUppercase: _uppercaseRegex.hasMatch(password),
      hasDigit: _digitRegex.hasMatch(password),
      hasSpecialChar: _specialCharRegex.hasMatch(password),
    );
  }
}
