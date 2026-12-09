import 'package:firebase_auth/firebase_auth.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/features/auth/data/datasources/firestore_user_dao.dart';
import 'package:wanderstay/features/auth/data/mappers/firebase_user_mapper.dart';
import 'package:wanderstay/features/auth/data/models/user_profile_dto.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_in_params.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_up_params.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';

/// [AuthRepository] implementation backed by [FirebaseAuth] and optional
/// [FirestoreUserDao] profile sync.
final class FirebaseAuthRepositoryImpl implements AuthRepository {
  /// Creates a [FirebaseAuthRepositoryImpl].
  FirebaseAuthRepositoryImpl(
    this._firebaseAuth, {
    FirestoreUserDao? userDao,
    DateTime Function()? now,
  })  : _userDao = userDao,
        _now = now ?? DateTime.now;

  final FirebaseAuth _firebaseAuth;
  final FirestoreUserDao? _userDao;
  final DateTime Function() _now;
  DateTime? _lastVerificationSentAt;
  DateTime? _lastPasswordResetSentAt;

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
    try {
      final UserCredential credential =
          await _firebaseAuth.signInWithEmailAndPassword(
        email: params.email,
        password: params.password,
      );
      final AuthUser? user = FirebaseUserMapper.toDomain(credential.user);
      if (user == null) throw const UnknownAuthException();
      return user;
    } on FirebaseAuthException catch (e) {
      throw FirebaseUserMapper.mapException(e);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const UnknownAuthException();
    }
  }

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

      // Persist user profile to Firestore (non-fatal if offline/restricted so
      // the created Auth account is never stranded).
      if (_userDao != null) {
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
      return reloaded ??
          AuthUser(
            uid: createdUser.uid,
            email: createdUser.email ?? params.email,
            displayName: params.name.isNotEmpty
                ? params.name
                : (createdUser.displayName ?? ''),
            emailVerified: createdUser.emailVerified,
          );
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
      return FirebaseUserMapper.toDomain(_firebaseAuth.currentUser);
    } on FirebaseAuthException catch (e) {
      if (_isSessionTerminatedError(e.code)) {
        _lastVerificationSentAt = null;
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
        return;
      }
      await refreshed.delete();
      _lastVerificationSentAt = null;
    } on FirebaseAuthException catch (e) {
      if (_isSessionTerminatedError(e.code)) {
        _lastVerificationSentAt = null;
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
    await _firebaseAuth.signOut();
  }

  static bool _isSessionTerminatedError(String code) {
    return code == 'user-not-found' ||
        code == 'user-disabled' ||
        code == 'user-token-expired';
  }
}
