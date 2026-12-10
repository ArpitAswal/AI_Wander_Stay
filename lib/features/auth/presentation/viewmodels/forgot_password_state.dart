import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';

/// Immutable state exposed by `ForgotPasswordCubit`.
class ForgotPasswordState extends Equatable {
  /// Creates a [ForgotPasswordState].
  const ForgotPasswordState({
    this.status = ForgotPasswordStatus.idle,
    this.submittedEmail = '',
    this.cooldownRemainingSeconds = 0,
    this.emailErrorKey,
    this.bannerKind,
    this.sentNoticeSequence = 0,
    this.isRetryable = false,
  });

  /// Current lifecycle phase (`idle`, `submitting`, `sent`, `resending`, `failure`).
  final ForgotPasswordStatus status;

  /// Normalized email address targeted by the latest reset request.
  final String submittedEmail;

  /// Seconds remaining in the shared 60-second resend cooldown (`0` = ready).
  final int cooldownRemainingSeconds;

  /// Inline field validation/server error key displayed under the email input.
  final AuthErrorKey? emailErrorKey;

  /// Localized banner error shown in [AuthErrorBanner] on failures.
  final ForgotPasswordBannerKind? bannerKind;

  /// Increments on each follow-up `"Resend email"` completion so the live-region
  /// confirmation announces cleanly.
  final int sentNoticeSequence;

  /// `true` when [bannerKind] supports a `"Retry"` action (e.g. network failure).
  final bool isRetryable;

  /// `true` while either an initial submit or follow-up resend is in flight.
  bool get isBusy =>
      status == ForgotPasswordStatus.submitting ||
      status == ForgotPasswordStatus.resending;

  /// `true` when the `"Check your email"` success view is active.
  bool get isSuccessView =>
      status == ForgotPasswordStatus.sent ||
      status == ForgotPasswordStatus.resending;

  /// `true` when submitting or resending is permitted (`!isBusy && cooldown == 0`).
  bool get canSend => !isBusy && cooldownRemainingSeconds <= 0;

  /// Returns an updated immutable copy of this state.
  ForgotPasswordState copyWith({
    ForgotPasswordStatus? status,
    String? submittedEmail,
    int? cooldownRemainingSeconds,
    AuthErrorKey? emailErrorKey,
    bool clearEmailError = false,
    ForgotPasswordBannerKind? bannerKind,
    bool clearBanner = false,
    int? sentNoticeSequence,
    bool? isRetryable,
  }) {
    return ForgotPasswordState(
      status: status ?? this.status,
      submittedEmail: submittedEmail ?? this.submittedEmail,
      cooldownRemainingSeconds:
          cooldownRemainingSeconds ?? this.cooldownRemainingSeconds,
      emailErrorKey:
          clearEmailError ? null : (emailErrorKey ?? this.emailErrorKey),
      bannerKind: clearBanner ? null : (bannerKind ?? this.bannerKind),
      sentNoticeSequence: sentNoticeSequence ?? this.sentNoticeSequence,
      isRetryable: clearBanner ? false : (isRetryable ?? this.isRetryable),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        submittedEmail,
        cooldownRemainingSeconds,
        emailErrorKey,
        bannerKind,
        sentNoticeSequence,
        isRetryable,
      ];
}
