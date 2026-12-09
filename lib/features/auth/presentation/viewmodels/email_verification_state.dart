import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';

/// Localization-mapped feedback kinds emitted inside [EmailVerificationState].
enum EmailVerificationNoticeKind {
  /// Confirmation that a verification email was sent.
  sent,

  /// Manual reload showed the user's email is still unverified.
  notVerifiedYet,

  /// Firebase rate-limited resend requests.
  tooManyRequests,

  /// Network connectivity failure during check, resend, or account discard.
  networkError,

  /// Unmapped resend/check failure.
  genericError,

  /// Unexpected failure while discarding an unverified account.
  discardFailed,
}

/// Immutable state exposed by `EmailVerificationCubit`.
class EmailVerificationState extends Equatable {
  /// Creates an [EmailVerificationState].
  const EmailVerificationState({
    this.email = '',
    this.status = EmailVerificationStatus.idle,
    this.cooldownRemainingSeconds = 0,
    this.showProminentHelpHint = false,
    this.noticeKind,
    this.noticeType,
    this.noticeSequence = 0,
    this.isRetryable = false,
  });

  /// Signed-in unverified user's email address displayed in the UI.
  final String email;

  /// Active async operation status (`idle`, `checking`, `resending`, `discarding`).
  final EmailVerificationStatus status;

  /// Seconds remaining before `"Resend email"` is enabled again (`0` = ready).
  final int cooldownRemainingSeconds;

  /// `true` once `AppConstants.verificationHelpHintDelaySeconds` (3 min) have
  /// elapsed since the last verification email was sent.
  final bool showProminentHelpHint;

  /// Structured key identifying the current inline live-region status message.
  final EmailVerificationNoticeKind? noticeKind;

  /// Severity styling classification for [noticeKind].
  final EmailVerificationNoticeType? noticeType;

  /// Monotonically incremented counter so repeated notices re-announce cleanly.
  final int noticeSequence;

  /// Whether the inline notice should expose a `"Retry"` action (e.g. network error).
  final bool isRetryable;

  /// `true` while any verification check, resend, or discard call is in flight.
  bool get isBusy => status != EmailVerificationStatus.idle;

  /// `true` while checking verification status (`"I've verified"`).
  bool get isChecking => status == EmailVerificationStatus.checking;

  /// `true` while resending the verification link.
  bool get isResending => status == EmailVerificationStatus.resending;

  /// `true` while reloading/deleting the account for `"Use a different email"`.
  bool get isDiscarding => status == EmailVerificationStatus.discarding;

  /// `true` when the resend button is enabled (idle and no cooldown remaining).
  bool get canResend => !isBusy && cooldownRemainingSeconds <= 0;

  /// Returns an updated immutable copy of this state.
  EmailVerificationState copyWith({
    String? email,
    EmailVerificationStatus? status,
    int? cooldownRemainingSeconds,
    bool? showProminentHelpHint,
    EmailVerificationNoticeKind? noticeKind,
    EmailVerificationNoticeType? noticeType,
    int? noticeSequence,
    bool? isRetryable,
    bool clearNotice = false,
  }) {
    return EmailVerificationState(
      email: email ?? this.email,
      status: status ?? this.status,
      cooldownRemainingSeconds:
          cooldownRemainingSeconds ?? this.cooldownRemainingSeconds,
      showProminentHelpHint:
          showProminentHelpHint ?? this.showProminentHelpHint,
      noticeKind: clearNotice ? null : (noticeKind ?? this.noticeKind),
      noticeType: clearNotice ? null : (noticeType ?? this.noticeType),
      noticeSequence: noticeSequence ?? this.noticeSequence,
      isRetryable: clearNotice ? false : (isRetryable ?? this.isRetryable),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        email,
        status,
        cooldownRemainingSeconds,
        showProminentHelpHint,
        noticeKind,
        noticeType,
        noticeSequence,
        isRetryable,
      ];
}
