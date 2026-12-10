import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';

/// Pure Dart domain entity representing an authenticated user's synced profile
/// across Cloud Firestore (`users/{uid}`) and the device-local SQLite cache.
///
/// Contains zero Flutter imports so it stays strictly decoupled from UI widgets
/// and platform storage engines (`AGENTS.md` §1.3).
final class UserProfile extends Equatable {
  /// Creates an immutable [UserProfile].
  const UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.emailVerified,
    this.photoUrl,
    this.providers = const <AuthProviderType>[],
    this.createdAt,
    this.updatedAt,
    this.lastSyncedAt,
  });

  /// Creates a [UserProfile] snapshot directly from an active [AuthUser].
  factory UserProfile.fromAuthUser(
    AuthUser user, {
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastSyncedAt,
  }) {
    return UserProfile(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      emailVerified: user.emailVerified,
      photoUrl: user.photoUrl,
      providers: List<AuthProviderType>.unmodifiable(user.providers),
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastSyncedAt: lastSyncedAt,
    );
  }

  /// Firebase user ID matching both Auth UID and `users/{uid}` primary key.
  final String uid;

  /// Primary email address associated with the account.
  final String email;

  /// User's display name (may be empty if not provided yet).
  final String displayName;

  /// Whether the user's email address has been verified.
  final bool emailVerified;

  /// Optional social profile avatar URL (`null` when unavailable).
  final String? photoUrl;

  /// Linked authentication methods (`password`, `google`).
  final List<AuthProviderType> providers;

  /// Server creation timestamp when synced from Cloud Firestore.
  final DateTime? createdAt;

  /// Last server update timestamp when synced from Cloud Firestore.
  final DateTime? updatedAt;

  /// Device timestamp recording when this profile was cached locally.
  final DateTime? lastSyncedAt;

  /// Lowercase normalized email useful for case-insensitive lookups.
  String get emailLowercase => email.trim().toLowerCase();

  /// Returns [displayName] if non-empty, otherwise falls back cleanly to the
  /// email local-part before `@` (or raw email).
  String get effectiveDisplayName {
    final String trimmed = displayName.trim();
    if (trimmed.isNotEmpty) return trimmed;
    final String normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty) return '';
    final int atIndex = normalizedEmail.indexOf('@');
    return atIndex > 0
        ? normalizedEmail.substring(0, atIndex)
        : normalizedEmail;
  }

  /// Returns an updated immutable copy of this [UserProfile].
  UserProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    bool? emailVerified,
    String? photoUrl,
    bool clearPhotoUrl = false,
    List<AuthProviderType>? providers,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastSyncedAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      emailVerified: emailVerified ?? this.emailVerified,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      providers: providers != null
          ? List<AuthProviderType>.unmodifiable(providers)
          : this.providers,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        uid,
        email,
        displayName,
        emailVerified,
        photoUrl,
        providers,
        createdAt,
        updatedAt,
        lastSyncedAt,
      ];
}
