import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';

/// Immutable UI state managed by `SignUpCubit`.
class SignUpState extends Equatable {
  /// Creates a [SignUpState].
  const SignUpState({
    this.status = SignUpStatus.idle,
    this.emailErrorKey,
    this.passwordErrorKey,
    this.bannerErrorKey,
    this.isRetryable = false,
    this.isEmailInUse = false,
  });

  /// Current submission status (`idle`, `submitting`, `failure`, `success`).
  final SignUpStatus status;

  /// Inline error key attached to the email input field.
  final AuthErrorKey? emailErrorKey;

  /// Inline error key attached to the password input field.
  final AuthErrorKey? passwordErrorKey;

  /// Top/form error banner key for non-field errors (network, rate limit, generic).
  final AuthErrorKey? bannerErrorKey;

  /// `true` when failure is transient (`NetworkAuthException`) and Retry applies.
  final bool isRetryable;

  /// `true` when email is already registered so UI offers a "Log in" action.
  final bool isEmailInUse;

  /// `true` while an async sign-up request is running.
  bool get isSubmitting => status == SignUpStatus.submitting;

  /// Returns an updated immutable copy of this state.
  SignUpState copyWith({
    SignUpStatus? status,
    AuthErrorKey? emailErrorKey,
    bool clearEmailError = false,
    AuthErrorKey? passwordErrorKey,
    bool clearPasswordError = false,
    AuthErrorKey? bannerErrorKey,
    bool clearBannerMessage = false,
    bool? isRetryable,
    bool? isEmailInUse,
  }) {
    return SignUpState(
      status: status ?? this.status,
      emailErrorKey:
          clearEmailError ? null : (emailErrorKey ?? this.emailErrorKey),
      passwordErrorKey: clearPasswordError
          ? null
          : (passwordErrorKey ?? this.passwordErrorKey),
      bannerErrorKey:
          clearBannerMessage ? null : (bannerErrorKey ?? this.bannerErrorKey),
      isRetryable: isRetryable ?? this.isRetryable,
      isEmailInUse: isEmailInUse ?? this.isEmailInUse,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        emailErrorKey,
        passwordErrorKey,
        bannerErrorKey,
        isRetryable,
        isEmailInUse,
      ];
}
