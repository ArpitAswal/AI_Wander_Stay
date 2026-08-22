import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';

import '../localization/app_locale.dart';

/// BuildContext extension that exposes the `AppStrings` helper via `context.strings`.
///
/// Provides clean, readable access to localized strings:
/// Example: `context.strings.appTitle`
extension LocalizationContextExtension on BuildContext {
  /// Returns an `AppStrings` instance bound to the current [BuildContext],
  /// which resolves all localization keys against the active locale.
  AppStrings get strings => AppStrings._(this);
}

/// Type-safe localization accessor for all user-facing strings in WanderStay.
///
/// Prevents typo bugs at compile time by using typed getters and standard keys.
class AppStrings {
  /// The BuildContext used to resolve the active locale's translation map.
  final BuildContext _context;

  /// Private constructor initialized via the `context.strings` extension.
  AppStrings._(this._context);

  // ── Dynamic Operator ──────────────────────────────────────────────────────

  /// Fallback operator for runtime-dynamic key access.
  /// Resolves any localization key string dynamically against the current context.
  String operator [](String key) => key.getString(_context);

  // ── Global Getters ────────────────────────────────────────────────────────

  /// Application title — shown in OS task switcher and browser tab.
  String get appTitle => AppLocale.appTitle.getString(_context);

  /// "Settings" label for navigation and headers.
  String get settings => AppLocale.settings.getString(_context);

  /// "Change Language" label for the locale picker action.
  String get changeLanguage => AppLocale.changeLanguage.getString(_context);

  /// Generic welcome/placeholder message used on debug presentation.
  String get helloMessage => AppLocale.helloMessage.getString(_context);

  /// Label for Email Address input field.
  String get emailAddress => AppLocale.emailAddress.getString(_context);

  /// Label for Password input field.
  String get password => AppLocale.password.getString(_context);

  /// Label for Confirm Password input field.
  String get confirmPassword => AppLocale.confirmPassword.getString(_context);

  /// Label for Full Name input field.
  String get fullName => AppLocale.fullName.getString(_context);

  /// Home screen app title.
  String get homeTitle => AppLocale.homeTitle.getString(_context);

  /// Welcome banner text for home screen.
  String get welcomeMessage => AppLocale.welcomeMessage.getString(_context);

  /// Header text for initialization failure error dialogs.
  String get initializationError =>
      AppLocale.initializationError.getString(_context);

  /// Detailed message for critical subsystem initialization errors.
  String get criticalSubsystemError =>
      AppLocale.criticalSubsystemError.getString(_context);

  String get locationRequired => AppLocale.locationRequired.getString(_context);
  String get locationExplanation =>
      AppLocale.locationExplanation.getString(_context);
  String get continueLabel => AppLocale.continueLabel.getString(_context);
  String get cancelLabel => AppLocale.cancelLabel.getString(_context);
  String get locationDenied => AppLocale.locationDenied.getString(_context);
  String get gotoSettings => AppLocale.gotoSettings.getString(_context);
  String get locationPermissionOff =>
      AppLocale.locationPermissionOff.getString(_context);
  String get enableLocationRationale =>
      AppLocale.enableLocationRationale.getString(_context);
  String get enableLabel => AppLocale.enableLabel.getString(_context);

  // ── Onboarding Getters ────────────────────────────────────────────────────

  /// Headline for onboarding slide 1.
  String get onboardingTitle1 => AppLocale.onboardingTitle1.getString(_context);

  /// Body text for onboarding slide 1.
  String get onboardingBody1 => AppLocale.onboardingBody1.getString(_context);

  /// Headline for onboarding slide 2.
  String get onboardingTitle2 => AppLocale.onboardingTitle2.getString(_context);

  /// Body text for onboarding slide 2.
  String get onboardingBody2 => AppLocale.onboardingBody2.getString(_context);

  /// Headline for onboarding slide 3.
  String get onboardingTitle3 => AppLocale.onboardingTitle3.getString(_context);

  /// Body text for onboarding slide 3.
  String get onboardingBody3 => AppLocale.onboardingBody3.getString(_context);

  /// Label for the "Skip" button that lets the user bypass onboarding.
  String get onboardingSkip => AppLocale.onboardingSkip.getString(_context);

  /// Label for the "Next" pagination button between slides.
  String get onboardingNext => AppLocale.onboardingNext.getString(_context);

  /// Label for the primary CTA button on the final onboarding slide.
  String get onboardingGetStarted =>
      AppLocale.onboardingGetStarted.getString(_context);

  // ── Auth UI Getters ────────────────────────────────────────────────────────

  /// Title header for the login view.
  String get welcomeTitle => AppLocale.welcomeTitle.getString(_context);

  /// Subtitle helper text for login.
  String get helperText => AppLocale.helperText.getString(_context);

  /// Checkbox text for saving login credentials.
  String get rememberMe => AppLocale.rememberMe.getString(_context);

  /// Link label for forgotten password screen.
  String get forgotPassword => AppLocale.forgotPassword.getString(_context);

  /// Text separator for alternative authentication providers.
  String get continueWith => AppLocale.continueWith.getString(_context);

  /// Label for sign in action button.
  String get signIn => AppLocale.signIn.getString(_context);

  /// Label for sign up action button.
  String get signUp => AppLocale.signUp.getString(_context);

  /// Screen title for registration form.
  String get createAccount => AppLocale.createAccount.getString(_context);

  /// Subtitle for registration form.
  String get signUpSubtitle => AppLocale.signUpSubtitle.getString(_context);

  /// Placeholder hint for full name input.
  String get nameHint => AppLocale.nameHint.getString(_context);

  /// Placeholder hint for email address input.
  String get emailHint => AppLocale.emailHint.getString(_context);

  /// Provider name string for Google.
  String get google => AppLocale.google.getString(_context);

  /// Provider name string for Apple.
  String get apple => AppLocale.apple.getString(_context);

  /// Social sign in button text for Google.
  String get signInWithGoogle => AppLocale.signInWithGoogle.getString(_context);

  /// Question text for switching to sign up view.
  String get dontHaveAccount => AppLocale.dontHaveAccount.getString(_context);

  /// Question text for switching to sign in view.
  String get alreadyHaveAccount =>
      AppLocale.alreadyHaveAccount.getString(_context);

  /// Screen title for password reset.
  String get resetPassword => AppLocale.resetPassword.getString(_context);

  /// Body explanation on how password reset works.
  String get resetPasswordInstructions =>
      AppLocale.resetPasswordInstructions.getString(_context);

  /// Primary button label on password reset screen.
  String get sendRecoveryLink => AppLocale.sendRecoveryLink.getString(_context);

  /// Notification text confirming reset email dispatch.
  String get passwordResetSent =>
      AppLocale.passwordResetSent.getString(_context);

  /// Screen title for email verification page.
  String get verifyEmail => AppLocale.verifyEmail.getString(_context);

  /// Description prefix for target verification email address.
  String get verificationLinkSentTo =>
      AppLocale.verificationLinkSentTo.getString(_context);

  /// Instructions for completing email verification.
  String get verifyEmailInstructions =>
      AppLocale.verifyEmailInstructions.getString(_context);

  /// Action button label to resend email verification.
  String get resendEmail => AppLocale.resendEmail.getString(_context);

  /// Notification text confirming verification email resend.
  String get verificationEmailResent =>
      AppLocale.verificationEmailResent.getString(_context);

  /// Cancel or Log out button text.
  String get cancelLogOut => AppLocale.cancelLogOut.getString(_context);

  /// Toast message when verification email is sent initially.
  String get verificationEmailSent =>
      AppLocale.verificationEmailSent.getString(_context);

  /// Button label for checking email verification status.
  String get checkVerificationStatus =>
      AppLocale.checkVerificationStatus.getString(_context);

  /// Error message when email is check but not yet verified.
  String get emailNotVerified => AppLocale.emailNotVerified.getString(_context);

  /// Label for returning to the sign in view.
  String get backToSignIn => AppLocale.backToSignIn.getString(_context);

  // ── Validation Error Getters ──────────────────────────────────────────────

  /// Error message when email input is empty.
  String get emailRequired => AppLocale.emailRequired.getString(_context);

  /// Error message when email format validation fails.
  String get invalidEmailFormat =>
      AppLocale.invalidEmailFormat.getString(_context);

  /// Error message when password input is empty.
  String get passwordRequired => AppLocale.passwordRequired.getString(_context);

  /// Error message when password length is less than 6 characters.
  String get passwordTooShort => AppLocale.passwordTooShort.getString(_context);

  /// Error message when confirm password input is empty.
  String get confirmPasswordRequired =>
      AppLocale.confirmPasswordRequired.getString(_context);

  /// Error message when passwords do not match.
  String get passwordsDoNotMatch =>
      AppLocale.passwordsDoNotMatch.getString(_context);

  /// Error message when full name input is empty.
  String get nameRequired => AppLocale.nameRequired.getString(_context);

  // ── Failure & Exception Error Getters ─────────────────────────────────────

  /// Localized text for invalid credentials failure.
  String get invalidCredentialsError =>
      AppLocale.invalidCredentialsError.getString(_context);

  /// Localized text for email already registered failure.
  String get emailAlreadyInUseError =>
      AppLocale.emailAlreadyInUseError.getString(_context);

  /// Localized text for weak password error.
  String get weakPasswordError =>
      AppLocale.weakPasswordError.getString(_context);

  /// Localized text when no user account is found.
  String get userNotFoundError =>
      AppLocale.userNotFoundError.getString(_context);

  /// Localized text for network issues.
  String get networkError => AppLocale.networkError.getString(_context);

  /// Localized text for generic unknown authentication errors.
  String get unknownAuthError => AppLocale.unknownAuthError.getString(_context);

  /// Localized text when Google sign in is aborted.
  String get googleSignInAbortedError =>
      AppLocale.googleSignInAbortedError.getString(_context);

  /// Localized text when Google sign in credential creation fails.
  String get googleSignInFailedError =>
      AppLocale.googleSignInFailedError.getString(_context);

  /// Localized text when Google ID token is missing.
  String get missingGoogleTokenError =>
      AppLocale.missingGoogleTokenError.getString(_context);

  /// Localized text when Apple sign in is not supported on platform.
  String get appleSignInNotSupportedError =>
      AppLocale.appleSignInNotSupportedError.getString(_context);

  // ── Navigation & Section Getters ──────────────────────────────────────────

  /// Localized label for Home section.
  String get home => AppLocale.home.getString(_context);

  /// Localized label for Categories section.
  String get categories => AppLocale.categories.getString(_context);

  /// Localized label for Map section.
  String get map => AppLocale.map.getString(_context);

  /// Localized label for History section.
  String get history => AppLocale.history.getString(_context);

  /// Localized label for Profile section.
  String get profile => AppLocale.profile.getString(_context);

  // ── Home Screen Getters ───────────────────────────────────────────────────

  /// Localized banner question for starting a journey.
  String get readyForAdventure =>
      AppLocale.readyForAdventure.getString(_context);

  /// Localized CTA button text to start exploring.
  String get startExploring => AppLocale.startExploring.getString(_context);

  /// Localized section header for recommendations.
  String get recommendedForYou =>
      AppLocale.recommendedForYou.getString(_context);

  /// Localized placeholder text when listings map is empty.
  String get noListingsAvailable =>
      AppLocale.noListingsAvailable.getString(_context);

  /// Placeholder shown before the first stay search runs.
  String get featuredStaysEmptyHint =>
      AppLocale.featuredStaysEmptyHint.getString(_context);

  /// Status text shown while a query is loading.
  String get loadingStaysFor => AppLocale.loadingStaysFor.getString(_context);

  /// Follow-up prompt after a failed search.
  String get searchAgainFor => AppLocale.searchAgainFor.getString(_context);

  // ── Stub Screen Getters ───────────────────────────────────────────────────

  /// Headline for placeholder "coming soon" views.
  String get comingSoon => AppLocale.comingSoon.getString(_context);

  /// Message body for placeholder views.
  String get notAvailableMessage =>
      AppLocale.notAvailableMessage.getString(_context);

  // ── Booking.com / Home Search Getters ─────────────────────────────────────

  String get enterCityCode => AppLocale.enterCityCode.getString(_context);
  String get search => AppLocale.search.getString(_context);
  String get price => AppLocale.price.getString(_context);
  String get dates => AppLocale.dates.getString(_context);
  String get detailsComingSoon =>
      AppLocale.detailsComingSoon.getString(_context);
  String get enterCityToSearch =>
      AppLocale.enterCityToSearch.getString(_context);
  String get noStaysFound => AppLocale.noStaysFound.getString(_context);
  String get bookingServiceUnavailable =>
      AppLocale.bookingServiceUnavailable.getString(_context);

  // ── Profile Screen Getters ────────────────────────────────────────────────

  /// Localized label for Dark Mode switch.
  String get darkMode => AppLocale.darkMode.getString(_context);

  /// Localized label for language list tile.
  String get language => AppLocale.language.getString(_context);

  /// Localized label for Sign Out action.
  String get signOut => AppLocale.signOut.getString(_context);
}
