import 'package:firebase_auth/firebase_auth.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';

/// Maps Firebase Auth SDK models and exceptions into domain types with safe
/// fallback defaults.
abstract final class FirebaseUserMapper {
  /// Converts a nullable Firebase [User] into a pure [AuthUser] domain entity.
  static AuthUser? toDomain(User? user) {
    if (user == null) return null;
    final List<AuthProviderType> providers = <AuthProviderType>[];
    for (final UserInfo info in user.providerData) {
      if (info.providerId == 'password' &&
          !providers.contains(AuthProviderType.password)) {
        providers.add(AuthProviderType.password);
      } else if (info.providerId == 'google.com' &&
          !providers.contains(AuthProviderType.google)) {
        providers.add(AuthProviderType.google);
      }
    }
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
      emailVerified: user.emailVerified,
      photoUrl: user.photoURL,
      providers: List<AuthProviderType>.unmodifiable(providers),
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
      'credential-already-in-use' ||
      'provider-already-linked' =>
        const CredentialAlreadyInUseAuthException(),
      'requires-recent-login' => const RequiresRecentLoginAuthException(),
      'network-request-failed' => const NetworkAuthException(),
      _ => const UnknownAuthException(),
    };
  }
}
