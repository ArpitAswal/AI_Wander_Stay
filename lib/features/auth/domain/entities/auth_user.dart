import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';

/// Immutable domain entity representing the active authenticated user.
///
/// Kept free of `package:flutter/material.dart` and `firebase_auth` types so
/// domain and presentation layers remain decoupled from Firebase SDK models.
class AuthUser extends Equatable {
  /// Creates an immutable [AuthUser].
  const AuthUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.emailVerified,
    this.photoUrl,
    this.providers = const <AuthProviderType>[],
  });

  /// Unique Firebase user identifier.
  final String uid;

  /// Primary email address (empty string if omitted by provider).
  final String email;

  /// Display name (empty string if not yet set).
  final String displayName;

  /// Whether the user's email address has been verified.
  final bool emailVerified;

  /// Profile photo URL provided on first social sign-in (if any).
  final String? photoUrl;

  /// Linked authentication providers (`password`, `google`).
  final List<AuthProviderType> providers;

  /// Returns an updated immutable copy of this user.
  AuthUser copyWith({
    String? uid,
    String? email,
    String? displayName,
    bool? emailVerified,
    String? photoUrl,
    List<AuthProviderType>? providers,
  }) {
    return AuthUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      emailVerified: emailVerified ?? this.emailVerified,
      photoUrl: photoUrl ?? this.photoUrl,
      providers: providers ?? this.providers,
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
      ];
}
