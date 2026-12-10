import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';

/// Domain outcome returned when federated social authentication succeeds.
class SocialSignInResult extends Equatable {
  /// Creates a [SocialSignInResult].
  const SocialSignInResult({
    required this.user,
    required this.isNewUser,
  });

  /// Authenticated domain user entity.
  final AuthUser user;

  /// `true` when this social sign-in provisioned a brand-new account.
  final bool isNewUser;

  @override
  List<Object?> get props => <Object?>[user, isNewUser];
}

/// Public metadata describing an in-memory pending provider link without ever
/// exposing the raw OAuth credential.
class PendingLink extends Equatable {
  /// Creates a [PendingLink].
  const PendingLink({
    required this.email,
    required this.provider,
  });

  /// Lowercase email address awaiting password confirmation to link [provider].
  final String email;

  /// Social provider credential held in memory (`google`).
  final AuthProviderType provider;

  @override
  List<Object?> get props => <Object?>[email, provider];
}
