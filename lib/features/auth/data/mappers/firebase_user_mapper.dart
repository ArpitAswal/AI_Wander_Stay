import 'package:firebase_auth/firebase_auth.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';

/// Maps Firebase Auth SDK models and exceptions into domain types with safe
/// fallback defaults.
abstract final class FirebaseUserMapper {
  /// Converts a nullable Firebase [User] into a pure [AuthUser] domain entity.
  static AuthUser? toDomain(User? user) {
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
      emailVerified: user.emailVerified,
    );
  }

  /// Maps a [FirebaseAuthException] to a typed [AuthException].
  static AuthException mapException(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' =>
        const InvalidCredentialsAuthException(),
      'email-already-in-use' => const EmailAlreadyInUseAuthException(),
      'weak-password' => const WeakPasswordAuthException(),
      'invalid-email' => const InvalidEmailAuthException(),
      'user-disabled' => const UserDisabledAuthException(),
      'too-many-requests' => const TooManyRequestsAuthException(),
      'operation-not-allowed' => const OperationNotAllowedAuthException(),
      'account-exists-with-different-credential' =>
        const AccountExistsWithDifferentCredentialAuthException(),
      'requires-recent-login' => const RequiresRecentLoginAuthException(),
      'network-request-failed' => const NetworkAuthException(),
      _ => const UnknownAuthException(),
    };
  }
}
