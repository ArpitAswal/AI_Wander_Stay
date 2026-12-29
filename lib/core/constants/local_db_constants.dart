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
  static const int databaseVersion = 4;

  /// Table caching authenticated user profile records keyed by `uid`.
  static const String tableUsers = 'users';

  /// Table storing bookmarked stays locally for guests and signed-in users.
  static const String tableSavedStays = 'saved_stays';

  /// Table storing masked/hashed guest check-in verification profiles per `uid`.
  ///
  /// Full raw Government ID numbers and raw 4–6 digit check-in PINs are never
  /// stored in SQLite; they stay encrypted in `SecureStorageService`.
  static const String tableCheckinProfiles = 'checkin_profiles';

  /// Table storing paid bookings whose Firestore batch commit failed so they
  /// reconcile automatically on the next connection / app launch by `attempt_id`.
  static const String tablePendingBookings = 'pending_bookings';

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

  // ── `saved_stays` Table Columns ────────────────────────────────────────────

  /// Primary key matching Booking.com `hotel_id`.
  static const String colStayId = 'stay_id';

  /// Property title from `searchHotels` (`property.name`).
  static const String colStayName = 'stay_name';

  /// City / destination display name.
  static const String colStayCity = 'city';

  /// Country label associated with the stay.
  static const String colStayCountry = 'country';

  /// Cover photo URL (`property.photoUrls.first`).
  static const String colCoverPhotoUrl = 'cover_photo_url';

  /// Normalized 0–5 star rating converted from Booking.com 0–10 review score.
  static const String colRatingOutOfFive = 'rating_out_of_five';

  /// Booking.com qualitative score label (`Excellent`, `Very Good`, etc.).
  static const String colReviewScoreWord = 'review_score_word';

  /// Total guest review count (`property.reviewCount`).
  static const String colReviewCount = 'review_count';

  /// Calculated per-night gross price (`grossPrice.value / nights`).
  static const String colNightlyPrice = 'nightly_price';

  /// ISO currency code returned in `grossPrice.currency` (`USD`, `AED`, `INR`).
  static const String colCurrencyCode = 'currency_code';

  /// Property type ID tag tracked locally (`property_type::204`, etc.).
  static const String colCategoryId = 'category_id';

  /// Raw serialized `StayListing` JSON payload for restoring full card details.
  static const String colPayloadJson = 'payload_json';

  /// UTC epoch milliseconds when the user tapped heart to save the stay.
  static const String colSavedAtMs = 'saved_at_ms';

  // ── `checkin_profiles` Table Columns ───────────────────────────────────────

  /// Primary key identifying the check-in profile (`primary`, `secondary`, or UUID).
  static const String colProfileId = 'profile_id';

  /// Guest full legal name for property check-in.
  static const String colFullName = 'full_name';

  /// Guest phone number required for property contact.
  static const String colPhone = 'phone';

  /// Masked representation of official Govt ID (e.g. `XXXX XXXX 1234`).
  static const String colGovtIdMasked = 'govt_id_masked';

  /// SHA-256 hex digest of normalized Govt ID number.
  static const String colGovtIdHash = 'govt_id_hash';

  /// SHA-256 hex digest of the 4–6 digit property check-in verification PIN.
  static const String colCheckinPinHash = 'checkin_pin_hash';

  /// Integer boolean (`1` = foreign visitor in India with passport responsibility, `0` = resident).
  static const String colIsForeignVisitor = 'is_foreign_visitor';

  /// Integer boolean (`1` = 4–6 digit verification PIN configured).
  static const String colHasCheckinPin = 'has_checkin_pin';

  // ── `pending_bookings` Table Columns ───────────────────────────────────────

  /// Deterministic booking document ID (`${attemptId}_$index`).
  static const String colBookingId = 'booking_id';

  /// Payment attempt ID preventing duplicate booking creation on retry.
  static const String colAttemptId = 'attempt_id';

  /// Matching cart document ID to delete when the batch commits to Firestore.
  static const String colCartDocId = 'cart_doc_id';
}
