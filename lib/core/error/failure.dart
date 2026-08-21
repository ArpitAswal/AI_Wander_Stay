import '../localization/app_locale.dart';

/// Base abstract domain failure representing all error conditions in WanderStay.
/// Holds a [messageKey] corresponding to an localization key in [AppLocale].
abstract class Failure {
  /// The key corresponding to a localized translation string in [AppLocale].
  final String messageKey;

  /// Creates a failure instance with the specified localization key.
  const Failure(this.messageKey);
}

/// Authentication specific domain failure parent.
class AuthFailure extends Failure {
  /// Constructs an AuthFailure using a localized message key.
  const AuthFailure(super.messageKey);
}

/// Failure thrown when user enters invalid email or password credentials.
class InvalidCredentialsFailure extends AuthFailure {
  /// Initializes with the localized invalid credentials error key.
  const InvalidCredentialsFailure() : super(AppLocale.invalidCredentialsError);
}

/// Failure thrown when attempting to register an email that already exists.
class EmailAlreadyInUseFailure extends AuthFailure {
  /// Initializes with the localized email already in use error key.
  const EmailAlreadyInUseFailure() : super(AppLocale.emailAlreadyInUseError);
}

/// Failure thrown when the provided password fails strength checks.
class WeakPasswordFailure extends AuthFailure {
  /// Initializes with the localized weak password error key.
  const WeakPasswordFailure() : super(AppLocale.weakPasswordError);
}

/// Failure thrown when user lookup yields no registered user account.
class UserNotFoundFailure extends AuthFailure {
  /// Initializes with the localized user not found error key.
  const UserNotFoundFailure() : super(AppLocale.userNotFoundError);
}

/// Failure thrown when internet connection or platform network requests fail.
class NetworkFailure extends AuthFailure {
  /// Initializes with the localized network error key.
  const NetworkFailure() : super(AppLocale.networkError);
}

/// Failure thrown when the stay discovery feed cannot be loaded or parsed.
class DiscoveryFailure extends Failure {
  /// Initializes with the localized discovery error key.
  const DiscoveryFailure(super.messageKey);
}

/// Failure thrown when user cancels or aborts Google sign in flow.
class GoogleSignInAbortedFailure extends AuthFailure {
  /// Initializes with the localized Google sign in aborted error key.
  const GoogleSignInAbortedFailure()
    : super(AppLocale.googleSignInAbortedError);
}

/// Failure thrown when Google authentication fails or credential creation errors out.
class GoogleSignInFailedFailure extends AuthFailure {
  /// Initializes with the localized Google sign in failed error key.
  const GoogleSignInFailedFailure() : super(AppLocale.googleSignInFailedError);
}

/// Failure thrown when Google authentication is missing required ID tokens.
class MissingGoogleTokenFailure extends AuthFailure {
  /// Initializes with the localized missing Google token error key.
  const MissingGoogleTokenFailure() : super(AppLocale.missingGoogleTokenError);
}

/// Failure thrown when Apple Sign In is not supported on the target platform configuration.
class AppleSignInNotSupportedFailure extends AuthFailure {
  /// Initializes with the localized Apple sign in not supported error key.
  const AppleSignInNotSupportedFailure()
    : super(AppLocale.appleSignInNotSupportedError);
}

/// Fallback failure for unhandled or unexpected authentication exceptions.
class UnknownAuthFailure extends AuthFailure {
  /// Constructs an unknown authentication failure, defaulting to the unknown auth error key.
  const UnknownAuthFailure([super.messageKey = AppLocale.unknownAuthError]);
}
