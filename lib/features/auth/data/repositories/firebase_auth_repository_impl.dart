import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/features/auth/data/datasources/firestore_user_dao.dart';
import 'package:wanderstay/features/auth/data/datasources/google_sign_in_client.dart';
import 'package:wanderstay/features/auth/data/mappers/firebase_user_mapper.dart';
import 'package:wanderstay/features/auth/data/models/user_profile_dto.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_in_params.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_up_params.dart';
import 'package:wanderstay/features/auth/domain/entities/social_auth_types.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/profile/domain/repositories/user_profile_repository.dart';

/// Builder signature converting Google tokens into a Firebase [AuthCredential].
typedef GoogleCredentialBuilder = AuthCredential Function(
  String? idToken,
  String? accessToken,
);

/// [AuthRepository] implementation backed by [FirebaseAuth], optional
/// [FirestoreUserDao] profile sync, and [GoogleSignInClient].
final class FirebaseAuthRepositoryImpl implements AuthRepository {
  /// Creates a [FirebaseAuthRepositoryImpl].
  FirebaseAuthRepositoryImpl(
    this._firebaseAuth, {
    FirestoreUserDao? userDao,
    UserProfileRepository? userProfileRepository,
    GoogleSignInClient? googleSignInClient,
    GoogleCredentialBuilder? googleCredentialBuilder,
    DateTime Function()? now,
  })  : _userDao = userDao,
        _userProfileRepository = userProfileRepository,
        _googleSignInClient = googleSignInClient,
        _googleCredentialBuilder = googleCredentialBuilder ??
            ((String? idToken, String? accessToken) =>
                GoogleAuthProvider.credential(
                  idToken: idToken,
                  accessToken: accessToken,
                )),
        _now = now ?? DateTime.now;

  final FirebaseAuth _firebaseAuth;
  final FirestoreUserDao? _userDao;
  final UserProfileRepository? _userProfileRepository;
  final GoogleSignInClient? _googleSignInClient;
  final GoogleCredentialBuilder _googleCredentialBuilder;
  final DateTime Function() _now;
  DateTime? _lastVerificationSentAt;
  DateTime? _lastPasswordResetSentAt;
  AuthCredential? _pendingLinkCredential;
  PendingLink? _pendingLink;
  AuthErrorKey? _lastLinkWarning;

  @override
  PendingLink? get pendingLink => _pendingLink;

  @override
  void cancelPendingLink() {
    _pendingLinkCredential = null;
    _pendingLink = null;
  }

  @override
  AuthErrorKey? consumeLastLinkWarning() {
    final AuthErrorKey? warning = _lastLinkWarning;
    _lastLinkWarning = null;
    return warning;
  }

  @override
  DateTime? get lastVerificationSentAt => _lastVerificationSentAt;

  @override
  DateTime? get lastPasswordResetSentAt => _lastPasswordResetSentAt;

  @override
  Future<void> setLanguageCode(String? languageCode) =>
      _firebaseAuth.setLanguageCode(languageCode);

  @override
  Stream<AuthUser?> get userChanges =>
      _firebaseAuth.userChanges().map(FirebaseUserMapper.toDomain);

  @override
  AuthUser? get currentUser =>
      FirebaseUserMapper.toDomain(_firebaseAuth.currentUser);

  @override
  Future<AuthUser> signInWithEmail(SignInParams params) async {
    _lastLinkWarning = null;
    final String normalizedEmail = params.email.trim().toLowerCase();
    final PendingLink? activePending = _pendingLink;
    final AuthCredential? pendingCred = _pendingLinkCredential;

    if (activePending != null &&
        activePending.email.trim().toLowerCase() != normalizedEmail) {
      // Clear mismatched pending credential before logging into a different account.
      cancelPendingLink();
    }

    try {
      final UserCredential credential =
          await _firebaseAuth.signInWithEmailAndPassword(
        email: params.email,
        password: params.password,
      );

      final User? signedInUser = credential.user;
      if (signedInUser != null &&
          pendingCred != null &&
          activePending != null &&
          activePending.email.trim().toLowerCase() == normalizedEmail) {
        await _attemptPendingCredentialLink(signedInUser, pendingCred);
      }

      final AuthUser? user = FirebaseUserMapper.toDomain(
          _firebaseAuth.currentUser ?? signedInUser);
      if (user == null) throw const UnknownAuthException();
      await _syncProfileSafely(user);
      return user;
    } on FirebaseAuthException catch (e) {
      throw FirebaseUserMapper.mapException(e);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const UnknownAuthException();
    }
  }

  Future<void> _attemptPendingCredentialLink(
    User signedInUser,
    AuthCredential pendingCred,
  ) async {
    cancelPendingLink();
    try {
      await signedInUser.linkWithCredential(pendingCred);
      try {
        await signedInUser.reload();
      } catch (reloadError) {
        if (kDebugMode) {
          debugPrint('[AuthRepository] Reload after link failed: $reloadError');
        }
      }
    } on FirebaseAuthException catch (linkError) {
      if (linkError.code == 'credential-already-in-use' ||
          linkError.code == 'provider-already-linked' ||
          linkError.code == 'email-already-in-use') {
        _lastLinkWarning = AuthErrorKey.credentialAlreadyInUse;
      } else {
        _lastLinkWarning = FirebaseUserMapper.mapException(linkError).errorKey;
      }
    } catch (_) {
      _lastLinkWarning = AuthErrorKey.unknown;
    }
  }

  @override
  Future<SocialSignInResult> signInWithGoogle() async {
    final GoogleSignInClient? client = _googleSignInClient;
    if (client == null) {
      throw const ProviderUnavailableAuthException();
    }

    final GoogleSignInPayload account = await client.authenticate();
    final AuthCredential googleCredential = _googleCredentialBuilder(
      account.idToken,
      account.accessToken,
    );

    try {
      final UserCredential credential =
          await _firebaseAuth.signInWithCredential(googleCredential);
      final User? signedInUser = credential.user;
      if (signedInUser == null) throw const UnknownAuthException();

      final bool isNewUser = credential.additionalUserInfo?.isNewUser ?? false;
      if (isNewUser) {
        await _hydrateAndPersistNewGoogleUser(signedInUser, account);
      }

      final AuthUser? mapped = FirebaseUserMapper.toDomain(
          _firebaseAuth.currentUser ?? signedInUser);
      final AuthUser finalUser = mapped ??
          AuthUser(
            uid: signedInUser.uid,
            email: signedInUser.email ?? account.email,
            displayName:
                (account.displayName ?? signedInUser.displayName ?? '').trim(),
            emailVerified: signedInUser.emailVerified,
            photoUrl: account.photoUrl ?? signedInUser.photoURL,
            providers: const <AuthProviderType>[AuthProviderType.google],
          );
      final SocialSignInResult result = SocialSignInResult(
        user: finalUser,
        isNewUser: isNewUser,
      );
      if (!isNewUser) {
        // Keep SQLite + Firestore up to date on returning logins without
        // duplicating the new-user hydration sync above.
        await _syncProfileSafely(finalUser);
      }
      return result;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'account-exists-with-different-credential') {
        final String email = (e.email ?? account.email).trim().toLowerCase();
        _pendingLinkCredential = e.credential ?? googleCredential;
        _pendingLink = PendingLink(
          email: email,
          provider: AuthProviderType.google,
        );
        throw const AccountExistsWithDifferentCredentialAuthException();
      }
      throw FirebaseUserMapper.mapException(e);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const UnknownAuthException();
    }
  }

  Future<void> _hydrateAndPersistNewGoogleUser(
    User user,
    GoogleSignInPayload account,
  ) async {
    final String name = (account.displayName ?? user.displayName ?? '').trim();
    final String? photo = account.photoUrl ?? user.photoURL;

    try {
      if (name.isNotEmpty && (user.displayName ?? '').trim().isEmpty) {
        await user.updateDisplayName(name);
      }
      if (photo != null &&
          photo.isNotEmpty &&
          (user.photoURL ?? '').trim().isEmpty) {
        await user.updatePhotoURL(photo);
      }
    } catch (profileErr) {
      if (kDebugMode) {
        debugPrint(
          '[AuthRepository] Google profile sync warning: $profileErr',
        );
      }
    }

    if (_userProfileRepository != null) {
      await _syncProfileSafely(
        AuthUser(
          uid: user.uid,
          email: user.email ?? account.email,
          displayName: name,
          emailVerified: user.emailVerified,
          photoUrl: photo,
          providers: const <AuthProviderType>[AuthProviderType.google],
        ),
      );
    } else if (_userDao != null) {
      try {
        final UserProfileDto? existing = await _userDao.getUserByUid(user.uid);
        if (existing == null) {
          await _userDao.upsertUser(
            UserProfileDto(
              uid: user.uid,
              displayName: name,
              email: user.email ?? account.email,
              emailVerified: user.emailVerified,
              photoUrl: photo,
              providers: const <AuthProviderType>[AuthProviderType.google],
            ),
          );
        }
      } on AppFirestoreException {
        // Non-fatal: Firebase Auth user is already active.
      }
    }

    try {
      await user.reload();
    } catch (reloadErr) {
      if (kDebugMode) {
        debugPrint('[AuthRepository] Google reload warning: $reloadErr');
      }
    }
  }

  // Future<SocialSignInResult> signInWithApple() async {
  //   // Deferred: Apple Sign-In is unsupported cleanly on Android and queued for Phase 3b.
  //   throw const ProviderUnavailableAuthException();
  // }

  @override
  Future<AuthUser> signUpWithEmail(SignUpParams params) async {
    try {
      final UserCredential credential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: params.email,
        password: params.password,
      );
      final User? createdUser = credential.user;
      if (createdUser == null) throw const UnknownAuthException();

      if (params.name.isNotEmpty) {
        await createdUser.updateDisplayName(params.name);
      }

      // Persist user profile directly when UserProfileRepository isn't wired.
      if (_userProfileRepository == null && _userDao != null) {
        try {
          await _userDao.upsertUser(
            UserProfileDto(
              uid: createdUser.uid,
              displayName: params.name,
              email: createdUser.email ?? params.email,
              emailVerified: createdUser.emailVerified,
            ),
          );
        } on AppFirestoreException {
          // Profile sync can be retried when verified or on next sign-in.
        }
      }

      // A failure sending the initial verification email does not fail sign-up;
      // the user can resend immediately from EmailVerificationScreen.
      try {
        await createdUser.sendEmailVerification();
        _lastVerificationSentAt = _now();
      } catch (_) {}

      // Reload so displayName and emailVerified reflect final server state.
      try {
        await createdUser.reload();
      } catch (_) {}

      final AuthUser? reloaded =
          FirebaseUserMapper.toDomain(_firebaseAuth.currentUser);
      final AuthUser createdAuthUser = reloaded ??
          AuthUser(
            uid: createdUser.uid,
            email: createdUser.email ?? params.email,
            displayName: params.name.isNotEmpty
                ? params.name
                : (createdUser.displayName ?? ''),
            emailVerified: createdUser.emailVerified,
          );
      if (_userProfileRepository != null) {
        await _syncProfileSafely(createdAuthUser);
      }
      return createdAuthUser;
    } on FirebaseAuthException catch (e) {
      throw FirebaseUserMapper.mapException(e);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const UnknownAuthException();
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(
        email: email.trim().toLowerCase(),
      );
      _lastPasswordResetSentAt = _now();
    } on FirebaseAuthException catch (e) {
      // Fold user-not-found into silent success to prevent account enumeration.
      if (e.code == 'user-not-found') {
        _lastPasswordResetSentAt = _now();
        return;
      }
      if (e.code == 'too-many-requests') {
        _lastPasswordResetSentAt = _now();
      }
      throw FirebaseUserMapper.mapException(e);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const UnknownAuthException();
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    final User? user = _firebaseAuth.currentUser;
    if (user == null) throw const RequiresRecentLoginAuthException();
    try {
      await user.sendEmailVerification();
      _lastVerificationSentAt = _now();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'too-many-requests') {
        _lastVerificationSentAt = _now();
      } else if (e.code == 'user-not-found') {
        throw const UserNotFoundAuthException();
      }
      throw FirebaseUserMapper.mapException(e);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const EmailSendFailedAuthException();
    }
  }

  @override
  Future<AuthUser?> reloadUser() async {
    final User? user = _firebaseAuth.currentUser;
    if (user == null) return null;
    try {
      await user.reload();
      final AuthUser? refreshed =
          FirebaseUserMapper.toDomain(_firebaseAuth.currentUser);
      if (refreshed != null) {
        await _syncProfileSafely(refreshed);
      }
      return refreshed;
    } on FirebaseAuthException catch (e) {
      if (_isSessionTerminatedError(e.code)) {
        _lastVerificationSentAt = null;
        await _clearLocalProfileSafely(user.uid);
        await _firebaseAuth.signOut();
        return null;
      }
      throw FirebaseUserMapper.mapException(e);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const UnknownAuthException();
    }
  }

  @override
  Future<void> discardUnverifiedAccount() async {
    final User? user = _firebaseAuth.currentUser;
    if (user == null) return;
    try {
      await user.reload();
      final User? refreshed = _firebaseAuth.currentUser;
      if (refreshed == null) {
        _lastVerificationSentAt = null;
        return;
      }
      if (refreshed.emailVerified) {
        await _syncProfileSafely(
          FirebaseUserMapper.toDomain(refreshed) ??
              AuthUser(
                uid: refreshed.uid,
                email: refreshed.email ?? '',
                displayName: refreshed.displayName ?? '',
                emailVerified: true,
              ),
        );
        return;
      }
      // Delete cloud + local user records before Auth user deletion so Firestore
      // `request.auth.uid == uid` security checks succeed while signed in.
      await _deleteProfileSafely(refreshed.uid);
      await refreshed.delete();
      _lastVerificationSentAt = null;
    } on FirebaseAuthException catch (e) {
      if (_isSessionTerminatedError(e.code)) {
        _lastVerificationSentAt = null;
        await _clearLocalProfileSafely(user.uid);
        await _firebaseAuth.signOut();
        return;
      }
      throw FirebaseUserMapper.mapException(e);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const UnknownAuthException();
    }
  }

  @override
  Future<void> reauthenticateWithEmail(String password) async {
    final User? user = _firebaseAuth.currentUser;
    final String? email = user?.email;
    if (user == null || email == null || email.isEmpty) {
      throw const RequiresRecentLoginAuthException();
    }
    try {
      final AuthCredential credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw FirebaseUserMapper.mapException(e);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const UnknownAuthException();
    }
  }

  @override
  Future<void> reauthenticateWithGoogle() async {
    final User? user = _firebaseAuth.currentUser;
    final GoogleSignInClient? googleClient = _googleSignInClient;
    if (user == null || googleClient == null) {
      throw const RequiresRecentLoginAuthException();
    }
    try {
      final GoogleSignInPayload account = await googleClient.authenticate();
      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: account.idToken,
        accessToken: account.accessToken,
      );
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw FirebaseUserMapper.mapException(e);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const UnknownAuthException();
    }
  }

  @override
  Future<void> deleteAccount({
    Future<void> Function(String uid)? onBeforeAuthDelete,
  }) async {
    final User? user = _firebaseAuth.currentUser;
    if (user == null) return;
    try {
      await user.reload();
      final User? refreshed = _firebaseAuth.currentUser;
      if (refreshed == null) {
        _lastVerificationSentAt = null;
        return;
      }
      final DateTime? lastSignIn = refreshed.metadata.lastSignInTime;
      if (lastSignIn == null ||
          _now().difference(lastSignIn) > const Duration(minutes: 4)) {
        throw const RequiresRecentLoginAuthException();
      }

      if (onBeforeAuthDelete != null) {
        await onBeforeAuthDelete(refreshed.uid);
      }
      await _deleteProfileSafely(refreshed.uid);
      await refreshed.delete();
      _lastVerificationSentAt = null;
      cancelPendingLink();
      _lastLinkWarning = null;
      if (_googleSignInClient != null) {
        await _googleSignInClient.signOut().timeout(
              const Duration(seconds: 2),
              onTimeout: () {},
            );
      }
    } on FirebaseAuthException catch (e) {
      if (_isSessionTerminatedError(e.code)) {
        _lastVerificationSentAt = null;
        await _clearLocalProfileSafely(user.uid);
        await _firebaseAuth.signOut();
        return;
      }
      throw FirebaseUserMapper.mapException(e);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const UnknownAuthException();
    }
  }

  @override
  Future<void> signOut() async {
    _lastVerificationSentAt = null;
    cancelPendingLink();
    _lastLinkWarning = null;
    await _clearLocalProfileSafely();
    if (_googleSignInClient != null) {
      await _googleSignInClient.signOut().timeout(
            const Duration(seconds: 2),
            onTimeout: () {},
          );
    }
    await _firebaseAuth.signOut();
  }

  Future<void> _syncProfileSafely(AuthUser user) async {
    if (_userProfileRepository == null) return;
    try {
      await _userProfileRepository.syncUserProfile(user);
    } catch (err) {
      if (kDebugMode) {
        debugPrint('[AuthRepository] Profile sync warning: $err');
      }
    }
  }

  Future<void> _deleteProfileSafely(String uid) async {
    try {
      if (_userProfileRepository != null) {
        await _userProfileRepository.deleteProfileData(uid);
      } else {
        await _userDao?.deleteUser(uid);
      }
    } catch (err) {
      if (kDebugMode) {
        debugPrint('[AuthRepository] Profile delete warning: $err');
      }
    }
  }

  Future<void> _clearLocalProfileSafely([String? uid]) async {
    if (_userProfileRepository == null) return;
    try {
      await _userProfileRepository.clearLocalProfile(uid);
    } catch (err) {
      if (kDebugMode) {
        debugPrint('[AuthRepository] Local profile clear warning: $err');
      }
    }
  }

  static bool _isSessionTerminatedError(String code) {
    return code == 'user-not-found' ||
        code == 'user-disabled' ||
        code == 'user-token-expired';
  }
}
