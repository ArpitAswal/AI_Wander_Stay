import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/enums/profile_enums.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/core/error/local_db_exception.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_state.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';
import 'package:wanderstay/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:wanderstay/features/profile/presentation/viewmodels/user_profile_state.dart';

/// App-wide singleton [Cubit] reactive to [SessionCubit] that keeps the active
/// user's [UserProfile] synchronized across on-device SQLite and Cloud Firestore.
///
/// Consumed by `ProfileScreen` (`ProfileUserCard`) and reusable by any future
/// feature (`ExploreScreen`, checkout prefill, Saved/Bookings sync).
class UserProfileCubit extends Cubit<UserProfileState> {
  /// Creates a [UserProfileCubit] and immediately attaches to [_sessionCubit].
  UserProfileCubit(
    this._profileRepository,
    this._sessionCubit,
  ) : super(_initialStateFromSession(_sessionCubit.state)) {
    _handleSessionState(_sessionCubit.state);
    _sessionSub = _sessionCubit.stream.listen(_handleSessionState);
  }

  final UserProfileRepository _profileRepository;
  final SessionCubit _sessionCubit;

  StreamSubscription<SessionState>? _sessionSub;
  StreamSubscription<UserProfile?>? _profileSub;
  String? _activeUid;

  static UserProfileState _initialStateFromSession(SessionState session) {
    final AuthUser? user = session.user;
    if (session.tier == AuthTier.guest || user == null) {
      return const UserProfileState(status: UserProfileStatus.guest);
    }
    return UserProfileState(
      status: UserProfileStatus.loaded,
      profile: UserProfile.fromAuthUser(user),
      isSyncing: true,
    );
  }

  void _handleSessionState(SessionState session) {
    if (session.isSigningOut) return;
    final AuthUser? user = session.user;
    if (session.tier == AuthTier.guest || user == null) {
      _activeUid = null;
      _profileSub?.cancel();
      _profileSub = null;
      if (!isClosed) {
        emit(const UserProfileState(status: UserProfileStatus.guest));
      }
      return;
    }

    final bool userSwitched = _activeUid != user.uid;
    _activeUid = user.uid;

    if (userSwitched) {
      _profileSub?.cancel();
      if (!isClosed) {
        // Optimistically seed from Firebase AuthUser while SQLite/Firestore resolve.
        emit(
          UserProfileState(
            status: UserProfileStatus.loaded,
            profile: UserProfile.fromAuthUser(user),
            isSyncing: true,
          ),
        );
      }

      _profileSub = _profileRepository.watchProfile(user.uid).listen(
        (UserProfile? cachedOrSynced) {
          if (isClosed || _activeUid != user.uid) return;
          if (cachedOrSynced != null) {
            emit(
              UserProfileState(
                status: UserProfileStatus.loaded,
                profile: cachedOrSynced,
                isSyncing: state.isSyncing,
              ),
            );
          }
        },
        onError: (_) {
          // Keep existing Auth fallback snapshot if local watch stream errors.
        },
      );
    }

    // Reconcile AuthUser <-> Firestore <-> SQLite whenever session tier/user changes.
    unawaited(_syncInBackground(user));
  }

  Future<void> _syncInBackground(AuthUser user) async {
    try {
      final UserProfile synced = await _profileRepository.syncUserProfile(user);
      if (isClosed || _activeUid != user.uid) return;
      emit(
        UserProfileState(
          status: UserProfileStatus.loaded,
          profile: synced,
          isSyncing: false,
          syncErrorSequence: state.syncErrorSequence,
        ),
      );
    } catch (error) {
      if (isClosed || _activeUid != user.uid) return;
      emit(
        state.copyWith(
          isSyncing: false,
          syncErrorKey: _mapSyncError(error),
          syncErrorSequence: state.syncErrorSequence + 1,
        ),
      );
    }
  }

  /// Explicitly triggers a Cloud Firestore refresh (e.g., pull-to-refresh) for
  /// the signed-in user, falling back safely to the SQLite cache if offline.
  Future<void> refresh() async {
    final AuthUser? user = _sessionCubit.state.user;
    if (user == null || _sessionCubit.state.tier == AuthTier.guest) return;

    emit(state.copyWith(isSyncing: true, clearSyncError: true));
    try {
      final UserProfile? refreshed = await _profileRepository.getProfile(
        user.uid,
        forceRefresh: true,
      );
      if (isClosed || _activeUid != user.uid) return;
      emit(
        UserProfileState(
          status: UserProfileStatus.loaded,
          profile: refreshed ?? state.profile ?? UserProfile.fromAuthUser(user),
          isSyncing: false,
          syncErrorSequence: state.syncErrorSequence,
        ),
      );
    } catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isSyncing: false,
            syncErrorKey: _mapSyncError(error),
            syncErrorSequence: state.syncErrorSequence + 1,
          ),
        );
      }
    }
  }

  static ProfileSyncErrorKey _mapSyncError(Object error) {
    if (error is FirestorePermissionDeniedException) {
      return ProfileSyncErrorKey.permissionDenied;
    }
    if (error is FirestoreUnavailableException ||
        error is FirestoreDeadlineExceededException) {
      return ProfileSyncErrorKey.offlineFallback;
    }
    if (error is LocalDbException) {
      return ProfileSyncErrorKey.localStorageFailed;
    }
    return ProfileSyncErrorKey.syncFailed;
  }

  @override
  Future<void> close() async {
    await _sessionSub?.cancel();
    await _profileSub?.cancel();
    return super.close();
  }
}
