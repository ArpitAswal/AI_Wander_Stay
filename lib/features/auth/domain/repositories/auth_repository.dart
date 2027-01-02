import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_in_params.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_up_params.dart';
import 'package:wanderstay/features/auth/domain/entities/social_auth_types.dart';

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

  /// Timestamp of the most recent verification email send (or rate-limit
  /// reset) in the current app session, or `null` if none is active.
  DateTime? get lastVerificationSentAt;

  /// Timestamp of the most recent password-reset email send (or rate-limit
  /// reset) in the current app session, or `null` if none is active.
  DateTime? get lastPasswordResetSentAt;

  /// Sets Firebase Auth's email language code (for example `'en'` or `'hi'`).
  Future<void> setLanguageCode(String? languageCode);

  /// Sends (or resends) the email verification link to the current user.
  Future<void> sendEmailVerification();

  /// Reloads the active Firebase user profile from the server so updated flags
  /// (such as `emailVerified`) propagate to [userChanges].
  ///
  /// Ends the local session and returns `null` if the account was deleted or
  /// disabled remotely.
  Future<AuthUser?> reloadUser();

  /// Deletes the current user only if `emailVerified == false`.
  ///
  /// Throws [RequiresRecentLoginAuthException] when Firebase demands fresh
  /// credentials before deleting the account.
  Future<void> discardUnverifiedAccount();

  /// Re-authenticates the active email/password user in-place using [password].
  Future<void> reauthenticateWithEmail(String password);

  /// Re-authenticates the active Google user in-place via Google Sign-In.
  Future<void> reauthenticateWithGoogle();

  /// Permanently deletes the signed-in account after running
  /// [onBeforeAuthDelete] while `request.auth.uid == uid` is still valid.
  ///
  /// Throws [RequiresRecentLoginAuthException] when Firebase requires a fresh
  /// sign-in before deleting the user.
  Future<void> deleteAccount({
    Future<void> Function(String uid)? onBeforeAuthDelete,
  });

  /// Signs in interactively using Google and Firebase Auth.
  Future<SocialSignInResult> signInWithGoogle();

  // Future<SocialSignInResult> signInWithApple(); // Deferred until Apple Sign-In is supported on Android/iOS.

  /// Metadata for an unconsumed in-memory OAuth credential awaiting password
  /// confirmation on `SignInScreen`, or `null`.
  PendingLink? get pendingLink;

  /// Discards any held in-memory pending link credential.
  void cancelPendingLink();

  /// Consumes any non-fatal warning generated while attempting to complete a
  /// pending link during `signInWithEmail`.
  AuthErrorKey? consumeLastLinkWarning();

  /// Signs out the current user.
  Future<void> signOut();
}
