import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';

/// Immutable UI state managed by `SignInCubit`.
class SignInState extends Equatable {
  /// Creates a [SignInState].
  const SignInState({
    this.status = SignInStatus.idle,
    this.emailError,
    this.passwordError,
    this.bannerMessage,
    this.isRetryable = false,
    this.isAccountDisabled = false,
    this.rememberMe = false,
  });

  /// Current submission lifecycle state (`idle`, `submitting`, `failure`, `success`).
  final SignInStatus status;

  /// Inline error message attached to the email field (`InvalidEmailAuthException`).
  final String? emailError;

  /// Optional inline error message attached to the password field.
  final String? passwordError;

  /// Form-level banner message for invalid credentials, disabled, rate limit,
  /// network, or generic failures.
  final String? bannerMessage;

  /// `true` when failure is transient (`NetworkAuthException`) and Retry applies.
  final bool isRetryable;

  /// `true` when `UserDisabledAuthException` applies so support contact is shown.
  final bool isAccountDisabled;

  /// `true` when the user opted to save credentials for subsequent logins.
  final bool rememberMe;

  /// `true` while an async sign-in request is running.
  bool get isSubmitting => status == SignInStatus.submitting;

  /// Returns an updated immutable copy of this state.
  SignInState copyWith({
    SignInStatus? status,
    String? emailError,
    bool clearEmailError = false,
    String? passwordError,
    bool clearPasswordError = false,
    String? bannerMessage,
    bool clearBannerMessage = false,
    bool? isRetryable,
    bool? isAccountDisabled,
    bool? rememberMe,
  }) {
    return SignInState(
      status: status ?? this.status,
      emailError: clearEmailError ? null : (emailError ?? this.emailError),
      passwordError:
          clearPasswordError ? null : (passwordError ?? this.passwordError),
      bannerMessage:
          clearBannerMessage ? null : (bannerMessage ?? this.bannerMessage),
      isRetryable: isRetryable ?? this.isRetryable,
      isAccountDisabled: isAccountDisabled ?? this.isAccountDisabled,
      rememberMe: rememberMe ?? this.rememberMe,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        emailError,
        passwordError,
        bannerMessage,
        isRetryable,
        isAccountDisabled,
        rememberMe,
      ];
}
