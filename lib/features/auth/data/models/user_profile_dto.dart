import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wanderstay/core/constants/local_db_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/network/dto/base_dto.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';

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
    this.photoUrl,
    this.providers = const <AuthProviderType>[],
    this.createdAt,
    this.updatedAt,
    this.lastSyncedAt,
  });

  /// Builds a [UserProfileDto] from an [AuthUser].
  factory UserProfileDto.fromAuthUser(AuthUser user) {
    return UserProfileDto(
      uid: user.uid,
      displayName: user.displayName,
      email: user.email,
      emailVerified: user.emailVerified,
      photoUrl: user.photoUrl,
      providers: user.providers,
    );
  }

  /// Builds a [UserProfileDto] from a [UserProfile] domain entity.
  factory UserProfileDto.fromUserProfile(UserProfile profile) {
    return UserProfileDto(
      uid: profile.uid,
      displayName: profile.displayName,
      email: profile.email,
      emailVerified: profile.emailVerified,
      photoUrl: profile.photoUrl,
      providers: profile.providers,
      createdAt: profile.createdAt,
      updatedAt: profile.updatedAt,
      lastSyncedAt: profile.lastSyncedAt,
    );
  }

  /// Defensive parser for SQLite `users` table rows.
  factory UserProfileDto.fromLocalMap(Map<String, Object?> row) {
    final String? rawPhoto = row[LocalDbConstants.colPhotoUrl] as String?;
    return UserProfileDto(
      uid: (row[LocalDbConstants.colUid] as String?) ?? '',
      displayName: (row[LocalDbConstants.colDisplayName] as String?) ?? '',
      email: (row[LocalDbConstants.colEmail] as String?) ?? '',
      emailVerified: (row[LocalDbConstants.colEmailVerified] as int? ?? 0) == 1,
      photoUrl: (rawPhoto == null || rawPhoto.trim().isEmpty) ? null : rawPhoto,
      providers: _parseLocalProviders(row[LocalDbConstants.colProviders]),
      createdAt: _parseEpochMs(row[LocalDbConstants.colCreatedAtMs]),
      updatedAt: _parseEpochMs(row[LocalDbConstants.colUpdatedAtMs]),
      lastSyncedAt: _parseEpochMs(row[LocalDbConstants.colLastSyncedAtMs]),
    );
  }

  /// Defensive parser for Firestore `DocumentSnapshot` maps.
  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    final String rawEmail = (json['email'] as String?) ?? '';
    final String? rawPhoto = json['photoUrl'] as String?;
    return UserProfileDto(
      uid: (json['uid'] as String?) ?? '',
      displayName: (json['displayName'] as String?) ?? '',
      email: rawEmail,
      emailVerified: (json['emailVerified'] as bool?) ?? false,
      photoUrl: (rawPhoto == null || rawPhoto.trim().isEmpty) ? null : rawPhoto,
      providers: _parseProviders(json['providers']),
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

  /// Optional social avatar URL saved on initial sign-in.
  final String? photoUrl;

  /// Linked auth providers (`password`, `google`).
  final List<AuthProviderType> providers;

  /// Server creation timestamp when read back from Firestore.
  final DateTime? createdAt;

  /// Server update timestamp when read back from Firestore.
  final DateTime? updatedAt;

  /// Device timestamp when read back from SQLite cache.
  final DateTime? lastSyncedAt;

  /// Converts this DTO to an [AuthUser] domain entity.
  AuthUser toDomain() {
    return AuthUser(
      uid: uid,
      email: email,
      displayName: displayName,
      emailVerified: emailVerified,
      photoUrl: photoUrl,
      providers: providers,
    );
  }

  /// Converts this DTO into the richer [UserProfile] domain entity.
  UserProfile toUserProfile({DateTime? syncedAtOverride}) {
    return UserProfile(
      uid: uid,
      email: email,
      displayName: displayName,
      emailVerified: emailVerified,
      photoUrl: photoUrl,
      providers: List<AuthProviderType>.unmodifiable(providers),
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastSyncedAt: syncedAtOverride ?? lastSyncedAt,
    );
  }

  /// Serializes this DTO into an on-device SQLite column map (`LocalDbConstants`).
  Map<String, Object?> toLocalMap({DateTime? syncedAt}) {
    final DateTime effectiveSynced =
        syncedAt ?? lastSyncedAt ?? DateTime.now().toUtc();
    return <String, Object?>{
      LocalDbConstants.colUid: uid,
      LocalDbConstants.colDisplayName: displayName,
      LocalDbConstants.colEmail: email,
      LocalDbConstants.colEmailLowercase: email.trim().toLowerCase(),
      LocalDbConstants.colEmailVerified: emailVerified ? 1 : 0,
      LocalDbConstants.colPhotoUrl:
          (photoUrl != null && photoUrl!.isNotEmpty) ? photoUrl : null,
      LocalDbConstants.colProviders: jsonEncode(
        providers.map((AuthProviderType p) => p.name).toList(growable: false),
      ),
      LocalDbConstants.colCreatedAtMs:
          createdAt?.toUtc().millisecondsSinceEpoch,
      LocalDbConstants.colUpdatedAtMs:
          (updatedAt ?? effectiveSynced).toUtc().millisecondsSinceEpoch,
      LocalDbConstants.colLastSyncedAtMs:
          effectiveSynced.toUtc().millisecondsSinceEpoch,
    };
  }

  @override
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'uid': uid,
      'displayName': displayName,
      'email': email,
      'emailLowercase': email.trim().toLowerCase(),
      'emailVerified': emailVerified,
      if (photoUrl != null && photoUrl!.isNotEmpty) 'photoUrl': photoUrl,
      if (providers.isNotEmpty)
        'providers': providers.map((AuthProviderType p) => p.name).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
      if (createdAt == null) 'createdAt': FieldValue.serverTimestamp(),
    };
  }

  static List<AuthProviderType> _parseProviders(Object? raw) {
    if (raw is! Iterable<dynamic>) return const <AuthProviderType>[];
    final List<AuthProviderType> result = <AuthProviderType>[];
    for (final Object? entry in raw) {
      if (entry == 'password' && !result.contains(AuthProviderType.password)) {
        result.add(AuthProviderType.password);
      } else if (entry == 'google' &&
          !result.contains(AuthProviderType.google)) {
        result.add(AuthProviderType.google);
      }
    }
    return result;
  }

  static List<AuthProviderType> _parseLocalProviders(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) {
      return const <AuthProviderType>[];
    }
    try {
      final Object? decoded = jsonDecode(raw);
      return _parseProviders(decoded);
    } catch (_) {
      // Defensive fallback if an unexpected comma-delimited string was stored.
      return _parseProviders(
        raw.split(',').map((String e) => e.trim()).toList(growable: false),
      );
    }
  }

  static DateTime? _parseDateTime(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  static DateTime? _parseEpochMs(Object? raw) {
    if (raw is int) {
      return DateTime.fromMillisecondsSinceEpoch(raw, isUtc: true);
    }
    return null;
  }
}
