import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';

/// Immutable UI state managed by `SignUpCubit`.
class SignUpState extends Equatable {
  /// Creates a [SignUpState].
  const SignUpState({
    this.status = SignUpStatus.idle,
    this.emailError,
    this.passwordError,
    this.bannerMessage,
    this.isRetryable = false,
    this.isEmailInUse = false,
  });

  /// Current submission status (`idle`, `submitting`, `failure`, `success`).
  final SignUpStatus status;

  /// Inline error message attached to the email input field.
  final String? emailError;

  /// Inline error message attached to the password input field.
  final String? passwordError;

  /// Top/form error banner message for non-field errors (network, rate limit, generic).
  final String? bannerMessage;

  /// `true` when failure is transient (`NetworkAuthException`) and Retry applies.
  final bool isRetryable;

  /// `true` when email is already registered so UI offers a "Log in" action.
  final bool isEmailInUse;

  /// `true` while an async sign-up request is running.
  bool get isSubmitting => status == SignUpStatus.submitting;

  /// Returns an updated immutable copy of this state.
  SignUpState copyWith({
    SignUpStatus? status,
    String? emailError,
    bool clearEmailError = false,
    String? passwordError,
    bool clearPasswordError = false,
    String? bannerMessage,
    bool clearBannerMessage = false,
    bool? isRetryable,
    bool? isEmailInUse,
  }) {
    return SignUpState(
      status: status ?? this.status,
      emailError: clearEmailError ? null : (emailError ?? this.emailError),
      passwordError:
          clearPasswordError ? null : (passwordError ?? this.passwordError),
      bannerMessage:
          clearBannerMessage ? null : (bannerMessage ?? this.bannerMessage),
      isRetryable: isRetryable ?? this.isRetryable,
      isEmailInUse: isEmailInUse ?? this.isEmailInUse,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        emailError,
        passwordError,
        bannerMessage,
        isRetryable,
        isEmailInUse,
      ];
}
