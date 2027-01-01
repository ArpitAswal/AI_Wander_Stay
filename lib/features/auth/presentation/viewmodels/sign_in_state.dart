import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/storage/biometric_credential_store.dart';

/// Immutable UI state managed by `SignInCubit`.
class SignInState extends Equatable {
  /// Creates a [SignInState].
  const SignInState({
    this.status = SignInStatus.idle,
    this.emailErrorKey,
    this.passwordErrorKey,
    this.bannerErrorKey,
    this.pendingLinkEmail,
    this.lastLinkWarningKey,
    this.didLinkGoogle = false,
    this.isRetryable = false,
    this.isAccountDisabled = false,
    this.rememberMe = false,
    this.savedBiometricAccount,
    this.isBiometricAuthenticating = false,
  });

  /// Current submission lifecycle state (`idle`, `submitting`, `failure`, `success`).
  final SignInStatus status;

  /// Inline error key attached to the email field (`InvalidEmailAuthException`).
  final AuthErrorKey? emailErrorKey;

  /// Optional inline error key attached to the password field.
  final AuthErrorKey? passwordErrorKey;

  /// Form-level banner error key for invalid credentials, disabled, rate limit,
  /// network, or generic failures.
  final AuthErrorKey? bannerErrorKey;

  /// Non-null when an in-memory Google credential awaits password sign-in to
  /// link with this email address.
  final String? pendingLinkEmail;

  /// Non-fatal link failure warning emitted after password login succeeds.
  final AuthErrorKey? lastLinkWarningKey;

  /// `true` when the latest email login also linked a pending Google credential.
  final bool didLinkGoogle;

  /// `true` when failure is transient (`NetworkAuthException`) and Retry applies.
  final bool isRetryable;

  /// `true` when `UserDisabledAuthException` applies so support contact is shown.
  final bool isAccountDisabled;

  /// `true` when the user opted to save credentials for subsequent logins.
  final bool rememberMe;

  /// Active biometric quick-login account on this device when opted in & supported.
  final SavedBiometricAccount? savedBiometricAccount;

  /// `true` while biometric verification or credential restoration is running.
  final bool isBiometricAuthenticating;

  /// `true` while an async sign-in request is running.
  bool get isSubmitting =>
      status == SignInStatus.submitting || isBiometricAuthenticating;

  /// Returns an updated immutable copy of this state.
  SignInState copyWith({
    SignInStatus? status,
    AuthErrorKey? emailErrorKey,
    bool clearEmailError = false,
    AuthErrorKey? passwordErrorKey,
    bool clearPasswordError = false,
    AuthErrorKey? bannerErrorKey,
    bool clearBannerMessage = false,
    String? pendingLinkEmail,
    bool clearPendingLink = false,
    AuthErrorKey? lastLinkWarningKey,
    bool clearLinkWarning = false,
    bool? didLinkGoogle,
    bool? isRetryable,
    bool? isAccountDisabled,
    bool? rememberMe,
    SavedBiometricAccount? savedBiometricAccount,
    bool clearSavedBiometricAccount = false,
    bool? isBiometricAuthenticating,
  }) {
    return SignInState(
      status: status ?? this.status,
      emailErrorKey:
          clearEmailError ? null : (emailErrorKey ?? this.emailErrorKey),
      passwordErrorKey: clearPasswordError
          ? null
          : (passwordErrorKey ?? this.passwordErrorKey),
      bannerErrorKey:
          clearBannerMessage ? null : (bannerErrorKey ?? this.bannerErrorKey),
      pendingLinkEmail:
          clearPendingLink ? null : (pendingLinkEmail ?? this.pendingLinkEmail),
      lastLinkWarningKey: clearLinkWarning
          ? null
          : (lastLinkWarningKey ?? this.lastLinkWarningKey),
      didLinkGoogle: didLinkGoogle ?? this.didLinkGoogle,
      isRetryable: isRetryable ?? this.isRetryable,
      isAccountDisabled: isAccountDisabled ?? this.isAccountDisabled,
      rememberMe: rememberMe ?? this.rememberMe,
      savedBiometricAccount: clearSavedBiometricAccount
          ? null
          : (savedBiometricAccount ?? this.savedBiometricAccount),
      isBiometricAuthenticating:
          isBiometricAuthenticating ?? this.isBiometricAuthenticating,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        emailErrorKey,
        passwordErrorKey,
        bannerErrorKey,
        pendingLinkEmail,
        lastLinkWarningKey,
        didLinkGoogle,
        isRetryable,
        isAccountDisabled,
        rememberMe,
        savedBiometricAccount,
        isBiometricAuthenticating,
      ];
}
