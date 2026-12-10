import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';

/// Domain contract managing dual-database persistence and synchronization of
/// [UserProfile] records across Cloud Firestore (`users/{uid}`) and the local
/// SQLite database.
abstract interface class UserProfileRepository {
  /// Emits the cached local profile immediately (when present) and continues
  /// emitting updates whenever local/cloud sync completes for [uid].
  Stream<UserProfile?> watchProfile(String uid);

  /// Fetches the profile for [uid] using a cache-first strategy unless
  /// [forceRefresh] is `true`, falling back to the local cache when offline.
  Future<UserProfile?> getProfile(String uid, {bool forceRefresh = false});

  /// Reconciles live [authUser] fields with Cloud Firestore and writes through
  /// to the local SQLite database without overwriting non-empty cloud metadata
  /// with empty values.
  Future<UserProfile> syncUserProfile(AuthUser authUser);

  /// Clears user-scoped records from the local SQLite cache on sign-out while
  /// keeping Cloud Firestore `users/{uid}` intact for future logins.
  Future<void> clearLocalProfile([String? uid]);

  /// Permanently removes profile records from **both** Cloud Firestore and the
  /// local SQLite database when the user confirms account deletion/discard.
  Future<void> deleteProfileData(String uid);
}
