import 'package:wanderstay/core/constants/local_db_constants.dart';
import 'package:wanderstay/core/network/dto/base_dto.dart';
import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';

/// Defensive DTO serializing [CheckinProfile] across Cloud Firestore
/// (`WanderStay/data/users/{uid}/checkin_profiles/{profileId}`) and local SQLite
/// (`checkin_profiles` table).
///
/// Only masked Government ID and SHA-256 digests are serialized here; raw
/// Govt ID and PIN values never touch SQLite or Firestore documents.
final class CheckinProfileDto implements BaseDto {
  /// Creates a [CheckinProfileDto].
  const CheckinProfileDto({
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

  /// Converts domain [CheckinProfile] into a DTO.
  factory CheckinProfileDto.fromDomain(CheckinProfile profile) {
    return CheckinProfileDto(
      id: profile.id,
      uid: profile.uid,
      fullName: profile.fullName,
      email: profile.email,
      phone: profile.phone,
      govtIdMasked: profile.govtIdMasked,
      govtIdHash: profile.govtIdHash,
      checkinPinHash: profile.checkinPinHash,
      isForeignVisitor: profile.isForeignVisitor,
      hasCheckinPin: profile.hasCheckinPin,
      createdAtMs: profile.createdAtMs,
      updatedAtMs: profile.updatedAtMs,
    );
  }

  /// Parses a SQLite row into [CheckinProfileDto].
  factory CheckinProfileDto.fromSqliteMap(Map<String, Object?> row) {
    return CheckinProfileDto(
      id: _readString(row[LocalDbConstants.colProfileId]),
      uid: _readString(row[LocalDbConstants.colUid]),
      fullName: _readString(row[LocalDbConstants.colFullName]),
      email: _readString(row[LocalDbConstants.colEmail]),
      phone: _readString(row[LocalDbConstants.colPhone]),
      govtIdMasked: _readString(row[LocalDbConstants.colGovtIdMasked]),
      govtIdHash: _readString(row[LocalDbConstants.colGovtIdHash]),
      checkinPinHash: _readString(row[LocalDbConstants.colCheckinPinHash]),
      isForeignVisitor:
          _readInt(row[LocalDbConstants.colIsForeignVisitor]) == 1,
      hasCheckinPin: _readInt(row[LocalDbConstants.colHasCheckinPin]) == 1,
      createdAtMs: _readInt(row[LocalDbConstants.colCreatedAtMs]),
      updatedAtMs: _readInt(row[LocalDbConstants.colUpdatedAtMs]),
    );
  }

  /// Parses a Cloud Firestore document snapshot defensively.
  factory CheckinProfileDto.fromFirestoreJson(
    Map<String, dynamic> json, {
    String? fallbackId,
  }) {
    final String parsedId = _readString(json['id']);
    return CheckinProfileDto(
      id: parsedId.isNotEmpty ? parsedId : (fallbackId?.trim() ?? ''),
      uid: _readString(json['uid']),
      fullName: _readString(json['fullName']),
      email: _readString(json['email']),
      phone: _readString(json['phone']),
      govtIdMasked: _readString(json['govtIdMasked']),
      govtIdHash: _readString(json['govtIdHash']),
      checkinPinHash: _readString(json['checkinPinHash']),
      isForeignVisitor: json['isForeignVisitor'] == true,
      hasCheckinPin: json['hasCheckinPin'] == true,
      createdAtMs: _readInt(json['createdAtMs']),
      updatedAtMs: _readInt(json['updatedAtMs']),
    );
  }

  /// Profile document ID.
  final String id;

  /// Owner Firebase Auth UID.
  final String uid;

  /// Guest full name.
  final String fullName;

  /// Read-only account email.
  final String email;

  /// Guest contact phone number.
  final String phone;

  /// Masked Govt ID (`XXXX XXXX 9012`).
  final String govtIdMasked;

  /// 64-char SHA-256 hex digest of Govt ID.
  final String govtIdHash;

  /// 64-char SHA-256 hex digest of check-in verification PIN.
  final String checkinPinHash;

  /// Foreign visitor flag.
  final bool isForeignVisitor;

  /// Whether a verification PIN digest is set.
  final bool hasCheckinPin;

  /// Creation UTC epoch ms.
  final int createdAtMs;

  /// Last update UTC epoch ms.
  final int updatedAtMs;

  /// Serializes to SQLite row map (`LocalDbConstants.tableCheckinProfiles`).
  Map<String, Object?> toSqliteMap() {
    return <String, Object?>{
      LocalDbConstants.colProfileId: id,
      LocalDbConstants.colUid: uid,
      LocalDbConstants.colFullName: fullName,
      LocalDbConstants.colEmail: email,
      LocalDbConstants.colPhone: phone,
      LocalDbConstants.colGovtIdMasked: govtIdMasked,
      LocalDbConstants.colGovtIdHash: govtIdHash,
      LocalDbConstants.colCheckinPinHash: checkinPinHash,
      LocalDbConstants.colIsForeignVisitor: isForeignVisitor ? 1 : 0,
      LocalDbConstants.colHasCheckinPin: hasCheckinPin ? 1 : 0,
      LocalDbConstants.colCreatedAtMs: createdAtMs,
      LocalDbConstants.colUpdatedAtMs: updatedAtMs,
    };
  }

  /// Serializes to Firestore/JSON payload matching `BaseDto` and `firestore.rules`.
  @override
  Map<String, dynamic> toJson() => toFirestoreJson();

  /// Serializes to Firestore document JSON matching `firestore.rules`.
  Map<String, dynamic> toFirestoreJson() {
    return <String, dynamic>{
      'id': id,
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'govtIdMasked': govtIdMasked,
      'govtIdHash': govtIdHash,
      'checkinPinHash': checkinPinHash,
      'isForeignVisitor': isForeignVisitor,
      'hasCheckinPin': hasCheckinPin,
      'createdAtMs': createdAtMs,
      'updatedAtMs': updatedAtMs,
    };
  }

  /// Converts to pure Dart domain [CheckinProfile], or `null` if required
  /// identifiers are invalid.
  CheckinProfile? toDomainOrNull() {
    if (id.isEmpty || uid.isEmpty || fullName.isEmpty || phone.isEmpty) {
      return null;
    }
    return CheckinProfile(
      id: id,
      uid: uid,
      fullName: fullName,
      email: email,
      phone: phone,
      govtIdMasked: govtIdMasked,
      govtIdHash: govtIdHash,
      checkinPinHash: checkinPinHash,
      isForeignVisitor: isForeignVisitor,
      hasCheckinPin: hasCheckinPin,
      createdAtMs: createdAtMs,
      updatedAtMs: updatedAtMs,
    );
  }

  static String _readString(Object? value) =>
      value is String ? value.trim() : '';

  static int _readInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return 0;
  }
}
