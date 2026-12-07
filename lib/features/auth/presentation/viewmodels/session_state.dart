import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';

/// Immutable app-wide authentication session state exposed by `SessionCubit`.
class SessionState extends Equatable {
  /// Creates a [SessionState].
  const SessionState({
    this.tier = AuthTier.guest,
    this.user,
    this.isSigningOut = false,
  });

  /// Active authorization tier (`guest`, `unverified`, or `verified`).
  final AuthTier tier;

  /// Active user profile when signed in (`null` when [tier] is [AuthTier.guest]).
  final AuthUser? user;

  /// `true` while an explicit sign-out call is in flight.
  final bool isSigningOut;

  /// `true` when there is no active Firebase user.
  bool get isGuest => tier == AuthTier.guest;

  /// `true` when signed in with an unverified email.
  bool get isUnverified => tier == AuthTier.unverified;

  /// `true` when signed in and verified.
  bool get isVerified => tier == AuthTier.verified;

  /// `true` when signed in (either [AuthTier.unverified] or [AuthTier.verified]).
  bool get isAuthenticated => tier != AuthTier.guest;

  /// Returns a copy of this state with updated fields.
  SessionState copyWith({
    AuthTier? tier,
    AuthUser? user,
    bool clearUser = false,
    bool? isSigningOut,
  }) {
    return SessionState(
      tier: tier ?? this.tier,
      user: clearUser ? null : (user ?? this.user),
      isSigningOut: isSigningOut ?? this.isSigningOut,
    );
  }

  @override
  List<Object?> get props => <Object?>[tier, user, isSigningOut];
}
