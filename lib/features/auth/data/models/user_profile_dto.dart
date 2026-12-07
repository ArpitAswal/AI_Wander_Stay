import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wanderstay/core/network/dto/base_dto.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';

/// Cloud Firestore DTO representing a user profile document at `users/{uid}`.
///
/// Stores indexed `uid` and `emailLowercase` fields alongside display metadata
/// so future queries can filter cleanly per user.
class UserProfileDto implements BaseDto {
  /// Creates a [UserProfileDto].
  const UserProfileDto({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.emailVerified,
    this.createdAt,
    this.updatedAt,
  });

  /// Builds a [UserProfileDto] from an [AuthUser].
  factory UserProfileDto.fromAuthUser(AuthUser user) {
    return UserProfileDto(
      uid: user.uid,
      displayName: user.displayName,
      email: user.email,
      emailVerified: user.emailVerified,
    );
  }

  /// Defensive parser for Firestore `DocumentSnapshot` maps.
  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    final String rawEmail = (json['email'] as String?) ?? '';
    return UserProfileDto(
      uid: (json['uid'] as String?) ?? '',
      displayName: (json['displayName'] as String?) ?? '',
      email: rawEmail,
      emailVerified: (json['emailVerified'] as bool?) ?? false,
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
    );
  }

  /// Firebase user ID (matches document ID `users/{uid}`).
  final String uid;

  /// User's display name.
  final String displayName;

  /// User's email address.
  final String email;

  /// Email verification status mirrored from Firebase Auth.
  final bool emailVerified;

  /// Server creation timestamp when read back from Firestore.
  final DateTime? createdAt;

  /// Server update timestamp when read back from Firestore.
  final DateTime? updatedAt;

  /// Converts this DTO to an [AuthUser] domain entity.
  AuthUser toDomain() {
    return AuthUser(
      uid: uid,
      email: email,
      displayName: displayName,
      emailVerified: emailVerified,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'uid': uid,
      'displayName': displayName,
      'email': email,
      'emailLowercase': email.trim().toLowerCase(),
      'emailVerified': emailVerified,
      'updatedAt': FieldValue.serverTimestamp(),
      if (createdAt == null) 'createdAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _parseDateTime(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }
}
