import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_state.dart';

/// App-wide singleton [Cubit] exposing the live authentication tier
/// (`guest`, `unverified`, `verified`) derived from Firebase `userChanges()`.
class SessionCubit extends Cubit<SessionState> {
  /// Creates a [SessionCubit] and subscribes to [_authRepository.userChanges].
  SessionCubit(
    this._authRepository,
    this._preferencesService,
  ) : super(_stateFromUser(_authRepository.currentUser)) {
    _userSub = _authRepository.userChanges.listen(_onUserChanged);
  }

  final AuthRepository _authRepository;
  final PreferencesService _preferencesService;
  StreamSubscription<AuthUser?>? _userSub;
  bool _holdUserChanges = false;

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

    if (!_preferencesService.isOnboardingCompleted && initialUser != null) {
      await _authRepository.signOut();
      emit(const SessionState(tier: AuthTier.guest));
      return;
    }

    emit(_stateFromUser(initialUser));
  }

  /// Reloads the Firebase user so server-side `emailVerified` changes emit to
  /// `GoRouter`'s `refreshListenable`.
  Future<void> refreshUser() async {
    final AuthUser? reloaded = await _authRepository.reloadUser();
    emit(_stateFromUser(reloaded));
  }

  /// Runs an atomic auth flow (such as sign-up + displayName + Firestore sync +
  /// reload) while suppressing intermediate `userChanges()` emissions so
  /// `AppRouteGuard` only redirects once the final `AuthUser` is ready.
  Future<AuthUser> runAtomicAuth(Future<AuthUser> Function() action) async {
    _holdUserChanges = true;
    try {
      final AuthUser user = await action();
      emit(_stateFromUser(user));
      return user;
    } finally {
      _holdUserChanges = false;
    }
  }

  /// Signs the current user out and returns the session to [AuthTier.guest].
  Future<void> signOut() async {
    if (state.isSigningOut) return;
    emit(state.copyWith(isSigningOut: true));
    try {
      await _authRepository.signOut();
      emit(const SessionState(tier: AuthTier.guest, isSigningOut: false));
    } catch (_) {
      emit(state.copyWith(isSigningOut: false));
      rethrow;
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
