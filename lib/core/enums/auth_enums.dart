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
