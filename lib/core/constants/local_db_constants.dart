/// Centralized SQLite local database schema constants for WanderStay.
///
/// Kept completely separate from `FirestorePaths` (remote cloud schema) and
/// `AppConstants` (UI/math scalar values) per `AGENTS.md` §1.6 & `CLAUDE.md` §3.
abstract final class LocalDbConstants {
  /// Filename of the application's on-device SQLite database.
  static const String databaseName = 'wander_stay.db';

  /// Current SQLite schema version passed to `openDatabase`.
  ///
  /// Bump monotonically whenever adding tables or columns in `onUpgrade`.
  static const int databaseVersion = 1;

  /// Table caching authenticated user profile records keyed by `uid`.
  static const String tableUsers = 'users';

  // ── `users` Table Columns ──────────────────────────────────────────────────

  /// Primary key matching Firebase Auth `uid`.
  static const String colUid = 'uid';

  /// User's full display name (falls back to empty string when unset).
  static const String colDisplayName = 'display_name';

  /// Email address preserving user/provider casing for UI display.
  static const String colEmail = 'email';

  /// Lowercased email for fast case-insensitive local queries/indexing.
  static const String colEmailLowercase = 'email_lowercase';

  /// Integer boolean flag (`1` verified, `0` unverified) mirroring Firebase Auth.
  static const String colEmailVerified = 'email_verified';

  /// Optional social profile avatar URL persisted from federated sign-in.
  static const String colPhotoUrl = 'photo_url';

  /// Comma-separated or JSON-encoded list of linked auth provider names (`password,google`).
  static const String colProviders = 'providers';

  /// Account creation timestamp stored as UTC epoch milliseconds (`int?`).
  static const String colCreatedAtMs = 'created_at_ms';

  /// Last profile update timestamp stored as UTC epoch milliseconds (`int?`).
  static const String colUpdatedAtMs = 'updated_at_ms';

  /// Timestamp recording when the row was last synced with Firestore/Auth (UTC epoch ms).
  static const String colLastSyncedAtMs = 'last_synced_at_ms';
}
