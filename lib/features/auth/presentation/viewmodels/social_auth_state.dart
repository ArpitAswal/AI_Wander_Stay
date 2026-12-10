import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';

/// Immutable UI state managed by `SocialAuthCubit`.
class SocialAuthState extends Equatable {
  /// Creates a [SocialAuthState].
  const SocialAuthState({
    this.status = SocialAuthStatus.idle,
    this.bannerErrorKey,
    this.pendingEmail,
    this.isRetryable = false,
    this.isAccountDisabled = false,
  });

  /// Current social auth phase (`idle`, `signingIn`, `accountExists`, `failure`).
  final SocialAuthStatus status;

  /// Localized failure key rendered in `AuthErrorBanner` when [status] is
  /// [SocialAuthStatus.failure].
  final AuthErrorKey? bannerErrorKey;

  /// Lowercase email needing password login to complete a pending Google link.
  final String? pendingEmail;

  /// `true` when failure is transient (`NetworkAuthException`) and Retry applies.
  final bool isRetryable;

  /// `true` when `UserDisabledAuthException` applies so support action displays.
  final bool isAccountDisabled;

  /// `true` while interactive Google authentication is running.
  bool get isBusy => status == SocialAuthStatus.signingIn;

  /// Returns an updated immutable copy of this state.
  SocialAuthState copyWith({
    SocialAuthStatus? status,
    AuthErrorKey? bannerErrorKey,
    bool clearBannerError = false,
    String? pendingEmail,
    bool clearPendingEmail = false,
    bool? isRetryable,
    bool? isAccountDisabled,
  }) {
    return SocialAuthState(
      status: status ?? this.status,
      bannerErrorKey:
          clearBannerError ? null : (bannerErrorKey ?? this.bannerErrorKey),
      pendingEmail:
          clearPendingEmail ? null : (pendingEmail ?? this.pendingEmail),
      isRetryable: isRetryable ?? this.isRetryable,
      isAccountDisabled: isAccountDisabled ?? this.isAccountDisabled,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        bannerErrorKey,
        pendingEmail,
        isRetryable,
        isAccountDisabled,
      ];
}
