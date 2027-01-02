import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_state.dart';
import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';
import 'package:wanderstay/features/checkin_profile/domain/repositories/checkin_profile_repository.dart';
import 'package:wanderstay/features/checkin_profile/presentation/viewmodels/checkin_profile_state.dart';

/// App-wide singleton [Cubit] synchronizing up to 2 Check-in Profiles across
/// Keychain/Keystore secrets, local SQLite, and Cloud Firestore
/// (`WanderStay/data/users/{uid}/checkin_profiles`).
class CheckinProfileCubit extends Cubit<CheckinProfileState> {
  /// Creates a [CheckinProfileCubit].
  CheckinProfileCubit(
    this._repository, {
    SessionCubit? sessionCubit,
  })  : _sessionCubit = sessionCubit,
        super(const CheckinProfileState()) {
    if (_sessionCubit != null) {
      _handleSession(_sessionCubit.state);
      _sessionSub = _sessionCubit.stream.listen(_handleSession);
    }
  }

  final CheckinProfileRepository _repository;
  final SessionCubit? _sessionCubit;

  StreamSubscription<SessionState>? _sessionSub;
  StreamSubscription<List<CheckinProfile>>? _localSub;
  String? _activeUid;
  int _syncGeneration = 0;

  void _handleSession(SessionState sessionState) {
    final AuthUser? user = sessionState.user;
    if (sessionState.tier == AuthTier.guest || user == null) {
      if (_activeUid != null) {
        unawaited(handleSignOut());
      } else {
        _resetToEmpty();
      }
      return;
    }

    if (_activeUid == user.uid && _localSub != null) return;
    _attachUser(user.uid);
  }

  void _attachUser(String uid) {
    _activeUid = uid;
    final int gen = ++_syncGeneration;
    _localSub?.cancel();

    emit(
      state.copyWith(
        isLoading: true,
        isOffline: false,
        hasError: false,
      ),
    );

    _localSub = _repository.watchLocalProfiles(uid).listen(
      (List<CheckinProfile> items) {
        if (isClosed || gen != _syncGeneration) return;
        final int safeIndex =
            items.isEmpty ? 0 : state.selectedIndex.clamp(0, items.length - 1);
        emit(
          state.copyWith(
            profiles: List<CheckinProfile>.unmodifiable(items),
            selectedIndex: safeIndex,
            isLoading: false,
          ),
        );
      },
      onError: (_) {
        if (isClosed || gen != _syncGeneration) return;
        emit(state.copyWith(isLoading: false));
      },
    );

    unawaited(_syncRemote(uid, gen));
  }

  Future<void> _syncRemote(String uid, int gen) async {
    try {
      await _repository.syncFromCloud(uid);
      if (isClosed || gen != _syncGeneration) return;
      emit(state.copyWith(isOffline: false, isLoading: false));
    } catch (_) {
      if (isClosed || gen != _syncGeneration) return;
      emit(state.copyWith(isOffline: true, isLoading: false));
    }
  }

  /// Flips between the 1st and 2nd Check-in Profile on Checkout.
  void toggleAlternateProfile() {
    if (state.profiles.length <= 1) return;
    final int next = (state.selectedIndex + 1) % state.profiles.length;
    emit(state.copyWith(selectedIndex: next));
  }

  /// Explicitly selects [index] as the active Check-in Profile on Checkout.
  void selectProfileIndex(int index) {
    if (index < 0 || index >= state.profiles.length) return;
    emit(state.copyWith(selectedIndex: index));
  }

  /// Reads raw encrypted Govt ID & PIN for prefilling Edit form on this device.
  Future<({String? govtIdNumber, String? checkinPin})> readLocalSecrets(
    String profileId,
  ) async {
    final String? uid = _activeUid;
    if (uid == null) return (govtIdNumber: null, checkinPin: null);
    return _repository.readLocalSecrets(uid: uid, profileId: profileId);
  }

  /// Saves (creates or edits) a Check-in Profile across SecureStorage, SQLite,
  /// and Firestore, returning the saved [CheckinProfile] or `null` on failure.
  Future<CheckinProfile?> saveProfile(CheckinProfileInput input) async {
    emit(state.copyWith(isSaving: true, hasError: false));
    try {
      final CheckinProfile saved = await _repository.saveProfile(input);
      if (isClosed) return saved;
      final List<CheckinProfile> updated = List<CheckinProfile>.from(
        state.profiles,
      );
      final int existingIdx =
          updated.indexWhere((CheckinProfile p) => p.id == saved.id);
      if (existingIdx >= 0) {
        updated[existingIdx] = saved;
      } else {
        updated.add(saved);
      }
      final int newSelected =
          updated.indexWhere((CheckinProfile p) => p.id == saved.id);
      emit(
        state.copyWith(
          profiles: List<CheckinProfile>.unmodifiable(updated),
          selectedIndex: newSelected >= 0 ? newSelected : 0,
          isSaving: false,
          isOffline: false,
          hasError: false,
        ),
      );
      return saved;
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false, hasError: true));
      }
      return null;
    }
  }

  /// Deletes [profileId] from SecureStorage, SQLite, and Cloud Firestore.
  Future<bool> deleteProfile(String profileId) async {
    final String? uid = _activeUid;
    if (uid == null) return false;
    emit(state.copyWith(isSaving: true, hasError: false));
    try {
      await _repository.deleteProfile(uid: uid, profileId: profileId);
      if (isClosed) return true;
      final List<CheckinProfile> remaining = state.profiles
          .where((CheckinProfile p) => p.id != profileId)
          .toList(growable: false);
      final int nextIndex = remaining.isEmpty
          ? 0
          : state.selectedIndex.clamp(0, remaining.length - 1);
      emit(
        state.copyWith(
          profiles: List<CheckinProfile>.unmodifiable(remaining),
          selectedIndex: nextIndex,
          isSaving: false,
          hasError: false,
        ),
      );
      return true;
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false, hasError: true));
      }
      return false;
    }
  }

  /// Clears local SQLite & Keychain Check-in Profile entries cleanly on sign-out.
  Future<void> handleSignOut() async {
    _syncGeneration++;
    _activeUid = null;
    await _localSub?.cancel();
    _localSub = null;
    await _repository.clearLocalData();
    _resetToEmpty();
  }

  /// Deletes all Check-in Profiles from Cloud Firestore, SQLite, and Keychain
  /// for the active user before permanent account deletion.
  Future<void> deleteAllProfilesForAccountDeletion() async {
    final String? uid = _activeUid;
    _syncGeneration++;
    _activeUid = null;
    await _localSub?.cancel();
    _localSub = null;
    if (uid != null && uid.isNotEmpty) {
      await _repository.deleteAllForUser(uid);
    } else {
      await _repository.clearLocalData();
    }
    _resetToEmpty();
  }

  void _resetToEmpty() {
    if (!isClosed) {
      emit(const CheckinProfileState());
    }
  }

  @override
  Future<void> close() async {
    await _sessionSub?.cancel();
    await _localSub?.cancel();
    return super.close();
  }
}
