import 'package:wanderstay/core/enums/auth_enums.dart';

/// Single sealed exception hierarchy for all authentication failures across
/// WanderStay.
///
/// Maps Firebase Auth error codes cleanly at the data boundary so Cubits/BLoCs
/// can switch exhaustively on [AuthException] without exposing raw SDK details.
sealed class AuthException implements Exception {
  /// Creates an [AuthException] with a safe user-facing fallback [message].
  const AuthException(this.message);

  /// Safe, human-readable message describing the authentication failure.
  final String message;

  /// Locale-independent error key resolved to localized copy in the UI layer.
  AuthErrorKey get errorKey => switch (this) {
        InvalidCredentialsAuthException() => AuthErrorKey.invalidCredentials,
        EmailAlreadyInUseAuthException() => AuthErrorKey.emailAlreadyInUse,
        WeakPasswordAuthException() => AuthErrorKey.weakPassword,
        InvalidEmailAuthException() => AuthErrorKey.invalidEmail,
        UserDisabledAuthException() => AuthErrorKey.userDisabled,
        TooManyRequestsAuthException() => AuthErrorKey.tooManyRequests,
        OperationNotAllowedAuthException() => AuthErrorKey.operationNotAllowed,
        AccountExistsWithDifferentCredentialAuthException() =>
          AuthErrorKey.accountExistsWithDifferentCredential,
        CredentialAlreadyInUseAuthException() =>
          AuthErrorKey.credentialAlreadyInUse,
        CancelledAuthException() => AuthErrorKey.cancelled,
        ProviderUnavailableAuthException() => AuthErrorKey.providerUnavailable,
        RequiresRecentLoginAuthException() => AuthErrorKey.requiresRecentLogin,
        NetworkAuthException() => AuthErrorKey.network,
        EmailSendFailedAuthException() => AuthErrorKey.emailSendFailed,
        UserNotFoundAuthException() => AuthErrorKey.userNotFound,
        UnknownAuthException() => AuthErrorKey.unknown,
      };

  @override
  String toString() => '$runtimeType($message)';
}

/// Invalid email or password during sign-in.
final class InvalidCredentialsAuthException extends AuthException {
  const InvalidCredentialsAuthException([
    super.message = 'Invalid email or password.',
  ]);
}

/// Account already exists for the provided email address.
final class EmailAlreadyInUseAuthException extends AuthException {
  const EmailAlreadyInUseAuthException([
    super.message = 'An account already exists with this email. Try to log in.',
  ]);
}

/// Password does not satisfy Firebase strength requirements.
final class WeakPasswordAuthException extends AuthException {
  const WeakPasswordAuthException([
    super.message = 'Please choose a stronger password.',
  ]);
}

/// Email address format is invalid.
final class InvalidEmailAuthException extends AuthException {
  const InvalidEmailAuthException([
    super.message = 'Enter a valid email address.',
  ]);
}

/// User account has been disabled in Firebase Auth.
final class UserDisabledAuthException extends AuthException {
  const UserDisabledAuthException([
    super.message = 'This account has been disabled.',
  ]);
}

/// Firebase rate limit triggered due to repeated attempts.
final class TooManyRequestsAuthException extends AuthException {
  const TooManyRequestsAuthException([
    super.message = 'Too many attempts. Please wait a moment and try again.',
  ]);
}

/// Email/password or provider sign-in method is disabled in Firebase Console.
final class OperationNotAllowedAuthException extends AuthException {
  const OperationNotAllowedAuthException([
    super.message = 'This sign-in method is currently unavailable.',
  ]);
}

/// Account already exists with a different sign-in provider (e.g., Google vs password).
final class AccountExistsWithDifferentCredentialAuthException
    extends AuthException {
  const AccountExistsWithDifferentCredentialAuthException([
    super.message =
        'An account already exists with this email using a different sign-in method.',
  ]);
}

/// Social credential is already linked to another Firebase account.
final class CredentialAlreadyInUseAuthException extends AuthException {
  const CredentialAlreadyInUseAuthException([
    super.message = 'This Google account is already linked to another account.',
  ]);
}

/// Interactive social sign-in picker was dismissed by the user.
final class CancelledAuthException extends AuthException {
  const CancelledAuthException([super.message = '']);
}

/// Social sign-in provider is unavailable or misconfigured on this device.
final class ProviderUnavailableAuthException extends AuthException {
  const ProviderUnavailableAuthException([
    super.message = 'Google Sign-In is unavailable on this device.',
  ]);
}

/// Sensitive operation requires a recent sign-in.
final class RequiresRecentLoginAuthException extends AuthException {
  const RequiresRecentLoginAuthException([
    super.message = 'Please sign in again to continue.',
  ]);
}

/// Network connectivity failure during authentication.
final class NetworkAuthException extends AuthException {
  const NetworkAuthException([
    super.message = 'Network error. Check your connection and try again.',
  ]);
}

/// Sending verification or password-reset email failed.
final class EmailSendFailedAuthException extends AuthException {
  const EmailSendFailedAuthException([
    super.message = 'Could not send email right now. Please try again.',
  ]);
}

/// User record no longer exists on Firebase Auth (deleted remotely).
final class UserNotFoundAuthException extends AuthException {
  const UserNotFoundAuthException([
    super.message = 'This account could not be found.',
  ]);
}

/// Unmapped or unexpected authentication error.
final class UnknownAuthException extends AuthException {
  const UnknownAuthException([
    super.message = 'Authentication failed. Please try again.',
  ]);
}
