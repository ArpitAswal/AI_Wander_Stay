/// Lifecycle statuses exposed by `UserProfileCubit` while syncing between
/// on-device SQLite cache and Cloud Firestore (`users/{uid}`).
enum UserProfileStatus {
  /// No signed-in session is active.
  guest,

  /// Initial SQLite / Firestore fetch is running with no cached record yet.
  loading,

  /// Profile data is available (either from SQLite cache or synced Firestore).
  loaded,

  /// Sync failed with no cached fallback available.
  failure,
}

/// Typed, localizable sync error keys emitted by `UserProfileCubit` so users
/// know whether an issue is offline/user-side or requires app support/admin help.
enum ProfileSyncErrorKey {
  /// Cloud Firestore denied access (`permission-denied`); requires admin/rules/support.
  permissionDenied,

  /// Device appears offline (`unavailable` / `deadline-exceeded`); cached data shown.
  offlineFallback,

  /// Failed to read or write the on-device SQLite database cache.
  localStorageFailed,

  /// Generic unexpected cloud sync error; retry or contact support.
  syncFailed,
}
