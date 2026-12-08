import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_in_params.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_up_params.dart';

/// Domain contract for authentication and session lifecycle operations.
abstract interface class AuthRepository {
  /// Emits whenever sign-in state, token refresh, or `emailVerified` changes.
  Stream<AuthUser?> get userChanges;

  /// Synchronous snapshot of the currently signed-in user, or `null`.
  AuthUser? get currentUser;

  /// Signs in an existing user with [params].
  Future<AuthUser> signInWithEmail(SignInParams params);

  /// Creates a new user account with [params], sets display name, syncs the
  /// Firestore profile document, sends verification email, and reloads user.
  Future<AuthUser> signUpWithEmail(SignUpParams params);

  /// Sends a password reset email to [email].
  Future<void> sendPasswordResetEmail(String email);

  /// Sends (or resends) the email verification link to the current user.
  Future<void> sendEmailVerification();

  /// Reloads the active Firebase user profile from the server so updated flags
  /// (such as `emailVerified`) propagate to [userChanges].
  Future<AuthUser?> reloadUser();

  /// Signs out the current user.
  Future<void> signOut();
}
