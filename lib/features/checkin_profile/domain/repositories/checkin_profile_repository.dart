import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';

/// Domain contract managing up to [maxProfiles] Check-in Profiles per user
/// across encrypted Keychain/Keystore secrets, on-device SQLite (`LocalCheckinProfileDao`),
/// and Cloud Firestore (`WanderStay/data/users/{uid}/checkin_profiles/{profileId}`).
abstract interface class CheckinProfileRepository {
  /// Maximum number of saved check-in verification profiles per account.
  static const int maxProfiles = 2;

  /// Emits cached check-in profiles for [uid] ordered oldest-first (`createdAtMs` asc).
  Stream<List<CheckinProfile>> watchLocalProfiles(String uid);

  /// Loads cached profiles from local SQLite for [uid].
  Future<List<CheckinProfile>> getLocalProfiles(String uid);

  /// Fetches cloud profiles from Firestore (`WanderStay/data/users/{uid}/checkin_profiles`)
  /// and mirrors them into local SQLite.
  Future<List<CheckinProfile>> syncFromCloud(String uid);

  /// Creates or updates a Check-in Profile (enforcing [maxProfiles] on create).
  ///
  /// Plaintext `govtIdNumber` and `checkinPin` are stored exclusively via
  /// `SecureStorageService` while SQLite & Firestore persist masked IDs + SHA-256 digests.
  Future<CheckinProfile> saveProfile(CheckinProfileInput input);

  /// Reads raw encrypted `govtIdNumber` & `checkinPin` from `SecureStorageService`
  /// when prefilling an edit form on the same device.
  Future<({String? govtIdNumber, String? checkinPin})> readLocalSecrets({
    required String uid,
    required String profileId,
  });

  /// Deletes [profileId] from `SecureStorageService`, SQLite, and Cloud Firestore.
  Future<void> deleteProfile({
    required String uid,
    required String profileId,
  });

  /// Deletes all Check-in Profiles for [uid] from Cloud Firestore, SQLite, and
  /// `SecureStorageService` (used during permanent account deletion).
  Future<void> deleteAllForUser(String uid);

  /// Clears all device-local SQLite & secure-storage check-in entries on sign-out.
  Future<void> clearLocalData();
}
