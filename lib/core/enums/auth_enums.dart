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
