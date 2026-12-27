import 'package:equatable/equatable.dart';

/// Immutable domain entity representing one verified guest Check-in Profile
/// persisted across `LocalCheckinProfileDao`, Cloud Firestore
/// (`WanderStay/data/users/{uid}/checkin_profiles/{profileId}`), and encrypted
/// Keychain/Keystore secrets (`SecureStorageService`).
///
/// Users can store at most 2 Check-in Profiles per account so a primary guest
/// and one alternate family member can be selected during Checkout.
final class CheckinProfile extends Equatable {
  /// Creates an immutable [CheckinProfile].
  const CheckinProfile({
    required this.id,
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.govtIdMasked,
    required this.govtIdHash,
    required this.checkinPinHash,
    required this.isForeignVisitor,
    required this.hasCheckinPin,
    required this.createdAtMs,
    required this.updatedAtMs,
  });

  /// Profile document ID (`profile_1`, `profile_2`, etc.).
  final String id;

  /// Owner Firebase Auth UID.
  final String uid;

  /// Guest full legal name shown to property reception.
  final String fullName;

  /// Read-only Firebase Auth account email linked to this booking profile.
  final String email;

  /// Guest contact phone number required before Checkout proceeds to payment.
  final String phone;

  /// Masked official Government ID (`XXXX XXXX 9012`, `XXXXXX234F`, etc.).
  final String govtIdMasked;

  /// 64-character SHA-256 digest of normalized Government ID number.
  final String govtIdHash;

  /// 64-character SHA-256 digest of the 4–6 digit check-in verification PIN.
  final String checkinPinHash;

  /// `true` when guest declared international visitor status in India
  /// accepting in-person passport verification and the 30% mismatch penalty.
  final bool isForeignVisitor;

  /// `true` when a 4–6 digit property check-in PIN is configured.
  final bool hasCheckinPin;

  /// UTC epoch milliseconds when this profile was created.
  final int createdAtMs;

  /// UTC epoch milliseconds of the most recent edit.
  final int updatedAtMs;

  @override
  List<Object?> get props => <Object?>[
        id,
        uid,
        fullName,
        email,
        phone,
        govtIdMasked,
        govtIdHash,
        checkinPinHash,
        isForeignVisitor,
        hasCheckinPin,
        createdAtMs,
        updatedAtMs,
      ];
}

/// Input payload submitted from `CheckinProfileFormScreen` when creating or
/// editing a [CheckinProfile].
final class CheckinProfileInput extends Equatable {
  /// Creates a [CheckinProfileInput].
  const CheckinProfileInput({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.govtIdNumber,
    required this.checkinPin,
    required this.isForeignVisitor,
    this.existingProfile,
  });

  /// Existing profile when editing from Profile screen (`null` when creating).
  final CheckinProfile? existingProfile;

  /// Authenticated owner UID.
  final String uid;

  /// Full name entered by the user.
  final String fullName;

  /// Account email (read-only from Firebase Auth).
  final String email;

  /// Required phone number.
  final String phone;

  /// Raw official Govt ID entered on form (stored only in Keychain/Keystore,
  /// masked + hashed for SQLite & Firestore).
  final String govtIdNumber;

  /// Raw 4–6 digit property check-in PIN (stored only in Keychain/Keystore,
  /// SHA-256 hashed for SQLite & Firestore).
  final String checkinPin;

  /// Whether user checked the Foreign visitor declaration.
  final bool isForeignVisitor;

  @override
  List<Object?> get props => <Object?>[
        existingProfile,
        uid,
        fullName,
        email,
        phone,
        govtIdNumber,
        checkinPin,
        isForeignVisitor,
      ];
}
