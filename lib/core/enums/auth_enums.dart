import 'package:wanderstay/core/constants/app_assets.dart';

/// Authentication tier exposed by `SessionCubit` and evaluated by `AppRouteGuard`.
enum AuthTier {
  /// No active Firebase session (`currentUser == null`).
  guest,

  /// Signed in with Email/Password, but `emailVerified == false`.
  unverified,

  /// Signed in and verified (`emailVerified == true` or federated provider).
  verified,
}

/// Legal markdown document types routed via `/legal/:document`.
enum LegalDocument {
  /// WanderStay Terms of Service (`assets/legal/terms_of_service.md`).
  terms(
    routeParam: 'terms',
    assetPath: AppAssets.termsOfService,
  ),

  /// WanderStay Privacy Policy (`assets/legal/privacy_policy.md`).
  privacy(
    routeParam: 'privacy',
    assetPath: AppAssets.privacyPolicy,
  );

  const LegalDocument({
    required this.routeParam,
    required this.assetPath,
  });

  /// URL path segment used in `/legal/:document`.
  final String routeParam;

  /// Bundled markdown asset path loaded by `LegalDocumentScreen`.
  final String assetPath;

  /// Resolves a route parameter string into a [LegalDocument], defaulting to
  /// [LegalDocument.terms] for unknown values.
  static LegalDocument fromRouteParam(String? value) {
    return switch (value) {
      'privacy' => LegalDocument.privacy,
      _ => LegalDocument.terms,
    };
  }
}

/// Submission lifecycle states exposed by `SignUpCubit`.
enum SignUpStatus {
  /// Waiting for user input.
  idle,

  /// Account creation in flight (fields and submit button disabled).
  submitting,

  /// Submission failed with field errors or a banner message.
  failure,

  /// Submission succeeded; navigation is handled by `AppRouteGuard`.
  success,
}

/// Submission lifecycle states exposed by `SignInCubit`.
enum SignInStatus {
  /// Waiting for user input.
  idle,

  /// Authentication request in flight (fields and submit button disabled).
  submitting,

  /// Submission failed with an email error or banner message.
  failure,

  /// Submission succeeded; navigation is handled by `AppRouteGuard`.
  success,
}

/// Async action states exposed by `EmailVerificationCubit`.
enum EmailVerificationStatus {
  /// Waiting for user action or background resume check.
  idle,

  /// Reloading the Firebase user to check `emailVerified`.
  checking,

  /// Resending the verification email.
  resending,

  /// Reloading and discarding an unverified account before switching email.
  discarding,
}

/// Severity classification for inline status feedback on `EmailVerificationScreen`.
enum EmailVerificationNoticeType {
  /// Confirmation message (such as `"Email sent"`).
  info,

  /// Non-fatal guidance (such as `"Not verified yet. Open the link in the email."`).
  warning,

  /// Recoverable error (rate limit, network failure, or unknown error).
  error,
}

/// Outcome of `SessionCubit.discardUnverifiedAccount()`.
enum DiscardAccountOutcome {
  /// Unverified account was deleted (or already gone remotely) and signed out.
  discarded,

  /// Firebase demanded re-authentication before delete, so the client fell back
  /// to plain sign-out.
  signedOutFallback,

  /// Re-check before delete detected `emailVerified == true`; delete aborted.
  alreadyVerified,
}

/// Lifecycle states exposed by `ForgotPasswordCubit`.
enum ForgotPasswordStatus {
  /// Waiting for user input on the email request form.
  idle,

  /// Initial password-reset request is in flight (`LoadingOverlay` visible).
  submitting,

  /// Request succeeded (anti-enumeration `"Check your email"` view active).
  sent,

  /// A follow-up `"Resend email"` request is in flight from the success view.
  resending,

  /// Submission failed with an inline email error or banner message.
  failure,
}

/// Localized banner categories emitted by `ForgotPasswordCubit`.
enum ForgotPasswordBannerKind {
  /// Firebase rate-limited reset requests.
  tooManyRequests,

  /// Network connectivity error (`Retry` action shown).
  networkError,

  /// Unmapped server/unknown error (`Retry` action shown).
  genericError,
}

/// Locale-independent authentication error keys stored in `SignInState`,
/// `SignUpState`, and `ForgotPasswordState` so UI error messages re-localize
/// immediately whenever app language changes.
enum AuthErrorKey {
  /// Invalid email or wrong password during sign-in.
  invalidCredentials,

  /// Account already exists for the email address during sign-up.
  emailAlreadyInUse,

  /// Password fails Firebase password strength rules.
  weakPassword,

  /// Email address syntax rejected by backend.
  invalidEmail,

  /// User account disabled by an administrator.
  userDisabled,

  /// Firebase rate limit exceeded.
  tooManyRequests,

  /// Sign-in/sign-up provider disabled in Firebase Console.
  operationNotAllowed,

  /// Email already registered under a different OAuth provider.
  accountExistsWithDifferentCredential,

  /// OAuth credential already belongs to another Firebase user account.
  credentialAlreadyInUse,

  /// Interactive federated sign-in flow cancelled by user.
  cancelled,

  /// Federated provider SDK is unavailable or unconfigured on this device.
  providerUnavailable,

  /// Sensitive action requires fresh sign-in.
  requiresRecentLogin,

  /// Offline or network connectivity interruption.
  network,

  /// Verification or password reset email dispatch failure.
  emailSendFailed,

  /// Account missing or deleted remotely.
  userNotFound,

  /// Fallback unexpected authentication failure.
  unknown,
}

/// Supported authentication providers attached to an [AuthUser].
enum AuthProviderType {
  /// Email & password authentication (`password`).
  password,

  /// Google federated sign-in (`google.com`).
  google,
  // apple, // Deferred until Apple Sign-In is supported cleanly across platforms.
}

/// Lifecycle states exposed by `SocialAuthCubit`.
enum SocialAuthStatus {
  /// Idle, no social sign-in request active.
  idle,

  /// Interactive social picker / Firebase credential exchange in flight.
  signingIn,

  /// Google credential hit `account-exists-with-different-credential`.
  accountExists,

  /// Recoverable error (disabled account, network, provider unavailable, unknown).
  failure,
}
