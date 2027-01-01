import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/storage/biometric_credential_store.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/core/storage/secure_storage_service.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_state.dart';

/// App-wide singleton [Cubit] exposing the live authentication tier
/// (`guest`, `unverified`, `verified`) derived from Firebase `userChanges()`.
class SessionCubit extends Cubit<SessionState> {
  /// Creates a [SessionCubit] and subscribes to [_authRepository.userChanges].
  SessionCubit(
    this._authRepository,
    this._preferencesService, {
    SecureStorageService? secureStorageService,
    BiometricCredentialStore? biometricCredentialStore,
    Future<void> Function()? onSignOutCleanup,
  })  : _secureStorageService = secureStorageService,
        _biometricCredentialStore = biometricCredentialStore,
        _onSignOutCleanup = onSignOutCleanup,
        super(_stateFromUser(_authRepository.currentUser)) {
    _userSub = _authRepository.userChanges.listen(_onUserChanged);
  }

  final AuthRepository _authRepository;
  final PreferencesService _preferencesService;
  final SecureStorageService? _secureStorageService;
  final BiometricCredentialStore? _biometricCredentialStore;
  final Future<void> Function()? _onSignOutCleanup;
  StreamSubscription<AuthUser?>? _userSub;
  bool _holdUserChanges = false;
  bool _redirectNextVerifyToSignUp = false;
  String? _sessionEmailPassword;

  /// Temporarily retains the current session's email password in memory only
  /// so enabling Biometric Sign-In from Preferences during the same session
  /// does not require re-entering the password. Cleared on sign-out.
  String? get sessionEmailPassword => _sessionEmailPassword;

  /// Caches the signed-in user's password strictly in memory for the active session.
  void cacheSessionEmailPassword(String? password) {
    _sessionEmailPassword =
        (password != null && password.isNotEmpty) ? password : null;
  }

  /// Consumes the one-shot post-discard flag instructing `AppRouteGuard`
  /// Rule 3 to redirect `/verify-email` directly to `/auth/sign-up`.
  bool consumeRedirectVerifyToSignUp() {
    final bool shouldRedirect = _redirectNextVerifyToSignUp;
    _redirectNextVerifyToSignUp = false;
    return shouldRedirect;
  }

  /// Resolves the initial Firebase session within [timeout] and reconciles
  /// stale iOS Keychain sessions when `onboarding_completed == false`.
  Future<void> bootstrap({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    AuthUser? initialUser;
    try {
      initialUser = await _authRepository.userChanges.first.timeout(timeout);
    } catch (_) {
      initialUser = _authRepository.currentUser;
    }

    _redirectNextVerifyToSignUp = false;
    if (!_preferencesService.isOnboardingCompleted && initialUser != null) {
      await _authRepository.signOut();
      emit(const SessionState(tier: AuthTier.guest));
      return;
    }

    emit(_stateFromUser(initialUser));
  }

  /// Reloads the Firebase user so server-side `emailVerified` changes emit to
  /// `GoRouter`'s `refreshListenable`, and returns the refreshed [AuthUser].
  Future<AuthUser?> refreshUser() async {
    final AuthUser? reloaded = await _authRepository.reloadUser();
    emit(_stateFromUser(reloaded));
    return reloaded;
  }

  /// Re-checks verification and deletes an unverified account so the user can
  /// register with a different email, falling back to plain sign-out when
  /// Firebase demands re-authentication.
  Future<DiscardAccountOutcome> discardUnverifiedAccount() async {
    _holdUserChanges = true;
    try {
      final AuthUser? reloaded = await _authRepository.reloadUser();
      if (reloaded != null && reloaded.emailVerified) {
        emit(_stateFromUser(reloaded));
        return DiscardAccountOutcome.alreadyVerified;
      }
      if (reloaded == null) {
        await _clearRememberedCredentials();
        await _onSignOutCleanup?.call();
        _redirectNextVerifyToSignUp = true;
        emit(const SessionState(tier: AuthTier.guest));
        return DiscardAccountOutcome.discarded;
      }

      try {
        await _authRepository.discardUnverifiedAccount();
        await _clearRememberedCredentials();
        await _onSignOutCleanup?.call();
        _redirectNextVerifyToSignUp = true;
        emit(const SessionState(tier: AuthTier.guest));
        return DiscardAccountOutcome.discarded;
      } on RequiresRecentLoginAuthException {
        await _authRepository.signOut();
        await _clearRememberedCredentials();
        await _onSignOutCleanup?.call();
        _redirectNextVerifyToSignUp = true;
        emit(const SessionState(tier: AuthTier.guest));
        return DiscardAccountOutcome.signedOutFallback;
      }
    } finally {
      _holdUserChanges = false;
    }
  }

  Future<void> _clearRememberedCredentials() async {
    await _preferencesService.setRememberMe(false);
    await _preferencesService.setRememberedEmail(null);
    await _secureStorageService?.writeRememberedPassword(null);
  }

  /// Runs an atomic auth flow (such as sign-up + displayName + Firestore sync +
  /// reload) while suppressing intermediate `userChanges()` emissions so
  /// `AppRouteGuard` only redirects once the final `AuthUser` is ready.
  Future<AuthUser> runAtomicAuth(Future<AuthUser> Function() action) async {
    _redirectNextVerifyToSignUp = false;
    _holdUserChanges = true;
    try {
      final AuthUser user = await action();
      emit(_stateFromUser(user));
      return user;
    } finally {
      _holdUserChanges = false;
    }
  }

  /// Soft Logout: signs the current user out and returns to [AuthTier.guest]
  /// while retaining any opted-in Biometric Sign-In credentials in Secure Storage.
  Future<void> signOut() => _performSignOut(clearBiometricCredentials: false);

  /// Hard Logout: clears stored biometric credentials, remembered login state,
  /// local user caches, and signs out cleanly. Invoked when deleting an account.
  Future<void> hardSignOutForAccountDeletion() =>
      _performSignOut(clearBiometricCredentials: true);

  Future<void> _performSignOut(
      {required bool clearBiometricCredentials}) async {
    if (state.isSigningOut) return;
    _redirectNextVerifyToSignUp = false;
    _sessionEmailPassword = null;
    _holdUserChanges = true;
    emit(state.copyWith(isSigningOut: true));
    try {
      // Sign out of Firebase / Google FIRST so any failure leaves local cubits
      // (Cart, Trips, Check-in Profile, Saved) intact instead of half-wiped.
      await _authRepository.signOut();
      if (clearBiometricCredentials) {
        await _biometricCredentialStore?.clearAll();
        await _clearRememberedCredentials();
      }
      if (_onSignOutCleanup != null) {
        try {
          await _onSignOutCleanup().timeout(const Duration(seconds: 3));
        } catch (_) {
          // Local cache cleanup must never block emitting guest state once
          // the underlying Firebase/Google session has signed out.
        }
      }
      emit(const SessionState(tier: AuthTier.guest, isSigningOut: false));
    } catch (_) {
      emit(state.copyWith(isSigningOut: false));
      rethrow;
    } finally {
      _holdUserChanges = false;
    }
  }

  void _onUserChanged(AuthUser? user) {
    if (_holdUserChanges) return;
    emit(_stateFromUser(user));
  }

  static SessionState _stateFromUser(AuthUser? user) {
    if (user == null) {
      return const SessionState(tier: AuthTier.guest);
    }
    return SessionState(
      tier: user.emailVerified ? AuthTier.verified : AuthTier.unverified,
      user: user,
    );
  }

  @override
  Future<void> close() async {
    await _userSub?.cancel();
    return super.close();
  }
}
