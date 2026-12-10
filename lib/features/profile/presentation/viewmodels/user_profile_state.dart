import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/profile_enums.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';

/// Immutable UI state managed by `UserProfileCubit`.
class UserProfileState extends Equatable {
  /// Creates a [UserProfileState].
  const UserProfileState({
    this.status = UserProfileStatus.guest,
    this.profile,
    this.isSyncing = false,
    this.syncErrorKey,
    this.syncErrorSequence = 0,
  });

  /// Current profile availability phase (`guest`, `loading`, `loaded`, `failure`).
  final UserProfileStatus status;

  /// Cached or synced [UserProfile] for the active session, or `null` for guests.
  final UserProfile? profile;

  /// `true` while background Cloud Firestore reconciliation is running.
  final bool isSyncing;

  /// Non-null when the latest Cloud Firestore or SQLite sync failed.
  final ProfileSyncErrorKey? syncErrorKey;

  /// Monotonically incremented whenever [syncErrorKey] is emitted so toast
  /// listeners fire once per failed sync attempt.
  final int syncErrorSequence;

  /// `true` when the user can retry the failed sync (offline / transient error).
  bool get isSyncRetryable =>
      syncErrorKey == ProfileSyncErrorKey.offlineFallback ||
      syncErrorKey == ProfileSyncErrorKey.syncFailed;

  /// `true` when the issue requires admin/support action (`permissionDenied` or
  /// persistent local DB failure).
  bool get isSupportActionable =>
      syncErrorKey == ProfileSyncErrorKey.permissionDenied ||
      syncErrorKey == ProfileSyncErrorKey.localStorageFailed;

  /// Returns an updated immutable copy of this state.
  UserProfileState copyWith({
    UserProfileStatus? status,
    UserProfile? profile,
    bool clearProfile = false,
    bool? isSyncing,
    ProfileSyncErrorKey? syncErrorKey,
    bool clearSyncError = false,
    int? syncErrorSequence,
  }) {
    return UserProfileState(
      status: status ?? this.status,
      profile: clearProfile ? null : (profile ?? this.profile),
      isSyncing: isSyncing ?? this.isSyncing,
      syncErrorKey: clearSyncError ? null : (syncErrorKey ?? this.syncErrorKey),
      syncErrorSequence: syncErrorSequence ?? this.syncErrorSequence,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        profile,
        isSyncing,
        syncErrorKey,
        syncErrorSequence,
      ];
}
