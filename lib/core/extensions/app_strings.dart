import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';

import '../localization/app_locale.dart';

/// BuildContext extension that exposes the `AppStrings` helper via `context.strings`.
///
/// Provides clean, readable access to localized strings:
/// Example: `context.strings.appTitle`
extension LocalizationContextExtension on BuildContext {
  AppStrings get strings => AppStrings._(this);
}

/// Type-safe localization accessor for all user-facing strings in WanderStay.
///
/// Prevents typo bugs at compile time by using typed getters and standard keys.
class AppStrings {
  final BuildContext _context;

  AppStrings._(this._context);

  // ── Dynamic Operator ──────────────────────────────────────────────────────

  String? operator [](String key) {
    if (AppLocale.en.containsKey(key)) {
      return key.getString(_context);
    }
    return null;
  }

  // ── Global Getters ────────────────────────────────────────────────────────

  String get appTitle => AppLocale.appTitle.getString(_context);

  String get settings => AppLocale.settings.getString(_context);

  String get changeLanguage => AppLocale.changeLanguage.getString(_context);

  String get helloMessage => AppLocale.helloMessage.getString(_context);

  String get emailAddress => AppLocale.emailAddress.getString(_context);

  String get password => AppLocale.password.getString(_context);

  String get confirmPassword => AppLocale.confirmPassword.getString(_context);

  String get fullName => AppLocale.fullName.getString(_context);

  String get homeTitle => AppLocale.homeTitle.getString(_context);

  String get welcomeMessage => AppLocale.welcomeMessage.getString(_context);

  String get initializationError =>
      AppLocale.initializationError.getString(_context);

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
  String get retry => AppLocale.retry.getString(_context);

  String get userFallback => AppLocale.userFallback.getString(_context);

  String get hotelsLabel => AppLocale.hotelsLabel.getString(_context);

  // ── Onboarding Getters ────────────────────────────────────────────────────

  String get onboardingTitle1 => AppLocale.onboardingTitle1.getString(_context);

  String get onboardingBody1 => AppLocale.onboardingBody1.getString(_context);

  String get onboardingTitle2 => AppLocale.onboardingTitle2.getString(_context);

  String get onboardingBody2 => AppLocale.onboardingBody2.getString(_context);

  String get onboardingTitle3 => AppLocale.onboardingTitle3.getString(_context);

  String get onboardingBody3 => AppLocale.onboardingBody3.getString(_context);

  String get onboardingSkip => AppLocale.onboardingSkip.getString(_context);

  String get onboardingNext => AppLocale.onboardingNext.getString(_context);

  String get onboardingGetStarted =>
      AppLocale.onboardingGetStarted.getString(_context);

  // ── Auth UI Getters ────────────────────────────────────────────────────────

  String get welcomeTitle => AppLocale.welcomeTitle.getString(_context);

  String get helperText => AppLocale.helperText.getString(_context);

  String get rememberMe => AppLocale.rememberMe.getString(_context);

  String get forgotPassword => AppLocale.forgotPassword.getString(_context);

  String get continueWith => AppLocale.continueWith.getString(_context);

  String get signIn => AppLocale.signIn.getString(_context);

  String get signUp => AppLocale.signUp.getString(_context);

  String get createAccount => AppLocale.createAccount.getString(_context);

  String get signUpSubtitle => AppLocale.signUpSubtitle.getString(_context);

  String get nameHint => AppLocale.nameHint.getString(_context);

  String get emailHint => AppLocale.emailHint.getString(_context);

  String get google => AppLocale.google.getString(_context);

  String get apple => AppLocale.apple.getString(_context);

  String get signInWithGoogle => AppLocale.signInWithGoogle.getString(_context);

  String get dontHaveAccount => AppLocale.dontHaveAccount.getString(_context);

  String get alreadyHaveAccount =>
      AppLocale.alreadyHaveAccount.getString(_context);

  String get resetPassword => AppLocale.resetPassword.getString(_context);

  String get resetPasswordInstructions =>
      AppLocale.resetPasswordInstructions.getString(_context);

  String get sendRecoveryLink => AppLocale.sendRecoveryLink.getString(_context);

  String get passwordResetSent =>
      AppLocale.passwordResetSent.getString(_context);

  String get verifyEmail => AppLocale.verifyEmail.getString(_context);

  String get verificationLinkSentTo =>
      AppLocale.verificationLinkSentTo.getString(_context);

  String get verifyEmailInstructions =>
      AppLocale.verifyEmailInstructions.getString(_context);

  String get resendEmail => AppLocale.resendEmail.getString(_context);

  String get verificationEmailResent =>
      AppLocale.verificationEmailResent.getString(_context);

  String get cancelLogOut => AppLocale.cancelLogOut.getString(_context);

  String get verificationEmailSent =>
      AppLocale.verificationEmailSent.getString(_context);

  String get checkVerificationStatus =>
      AppLocale.checkVerificationStatus.getString(_context);

  String get emailNotVerified => AppLocale.emailNotVerified.getString(_context);

  String get backToSignIn => AppLocale.backToSignIn.getString(_context);

  // ── Validation Error Getters ──────────────────────────────────────────────

  String get emailRequired => AppLocale.emailRequired.getString(_context);

  String get invalidEmailFormat =>
      AppLocale.invalidEmailFormat.getString(_context);

  String get passwordRequired => AppLocale.passwordRequired.getString(_context);

  String get passwordTooShort => AppLocale.passwordTooShort.getString(_context);

  String get confirmPasswordRequired =>
      AppLocale.confirmPasswordRequired.getString(_context);

  String get passwordsDoNotMatch =>
      AppLocale.passwordsDoNotMatch.getString(_context);

  String get nameRequired => AppLocale.nameRequired.getString(_context);

  // ── Failure & Exception Error Getters ─────────────────────────────────────

  String get invalidCredentialsError =>
      AppLocale.invalidCredentialsError.getString(_context);

  String get emailAlreadyInUseError =>
      AppLocale.emailAlreadyInUseError.getString(_context);

  String get weakPasswordError =>
      AppLocale.weakPasswordError.getString(_context);

  String get userNotFoundError =>
      AppLocale.userNotFoundError.getString(_context);

  String get networkError => AppLocale.networkError.getString(_context);

  String get unknownAuthError => AppLocale.unknownAuthError.getString(_context);

  String get googleSignInAbortedError =>
      AppLocale.googleSignInAbortedError.getString(_context);

  String get googleSignInFailedError =>
      AppLocale.googleSignInFailedError.getString(_context);

  String get missingGoogleTokenError =>
      AppLocale.missingGoogleTokenError.getString(_context);

  String get appleSignInNotSupportedError =>
      AppLocale.appleSignInNotSupportedError.getString(_context);

  // ── Navigation & Section Getters ──────────────────────────────────────────

  String get home => AppLocale.home.getString(_context);

  String get categories => AppLocale.categories.getString(_context);

  String get map => AppLocale.map.getString(_context);

  String get history => AppLocale.history.getString(_context);

  String get profile => AppLocale.profile.getString(_context);

  // ── Home Screen Getters ───────────────────────────────────────────────────

  String get readyForAdventure =>
      AppLocale.readyForAdventure.getString(_context);

  String get startExploring => AppLocale.startExploring.getString(_context);

  String get recommendedForYou =>
      AppLocale.recommendedForYou.getString(_context);

  String get noListingsAvailable =>
      AppLocale.noListingsAvailable.getString(_context);

  String get featuredStaysEmptyHint =>
      AppLocale.featuredStaysEmptyHint.getString(_context);

  String get updatingStays => AppLocale.updatingStays.getString(_context);

  String get searchAgainFor => AppLocale.searchAgainFor.getString(_context);

  // ── Stub Screen Getters ───────────────────────────────────────────────────

  String get comingSoon => AppLocale.comingSoon.getString(_context);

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

  String get darkMode => AppLocale.darkMode.getString(_context);

  String get language => AppLocale.language.getString(_context);

  String get signOut => AppLocale.signOut.getString(_context);
}
