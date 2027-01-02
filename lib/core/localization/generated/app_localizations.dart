import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi')
  ];

  /// Application display name shown in titles and headers
  ///
  /// In en, this message translates to:
  /// **'WanderStay'**
  String get appTitle;

  /// Primary label for browsing vacation and event rentals
  ///
  /// In en, this message translates to:
  /// **'Explore stays'**
  String get exploreStays;

  /// Greeting message shown to signed-in guests
  ///
  /// In en, this message translates to:
  /// **'Welcome, {guestName}'**
  String welcomeGuest(String guestName);

  /// Skip button label on onboarding pages before the last slide
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Primary button label advancing to the next onboarding slide
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// Primary button label on the final onboarding slide
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// Accessibility label announced for the onboarding page indicator
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String onboardingPageSemantic(int current, int total);

  /// Title for onboarding slide 1
  ///
  /// In en, this message translates to:
  /// **'Find stays that fit the trip'**
  String get onboardingSlide1Title;

  /// Description for onboarding slide 1
  ///
  /// In en, this message translates to:
  /// **'Browse villas, lofts and event spaces by destination, dates and guests.'**
  String get onboardingSlide1Description;

  /// Title for onboarding slide 2
  ///
  /// In en, this message translates to:
  /// **'Plan stays and events'**
  String get onboardingSlide2Title;

  /// Description for onboarding slide 2
  ///
  /// In en, this message translates to:
  /// **'Filter by capacity and amenities for weddings, reunions and weekends away.'**
  String get onboardingSlide2Description;

  /// Title for onboarding slide 3
  ///
  /// In en, this message translates to:
  /// **'Browse first, log in later'**
  String get onboardingSlide3Title;

  /// Description for onboarding slide 3
  ///
  /// In en, this message translates to:
  /// **'Explore freely. Create an account only when you save or request a booking.'**
  String get onboardingSlide3Description;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpTitle;

  /// No description provided for @creatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating account...'**
  String get creatingAccount;

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join WanderStay in a minute.'**
  String get signUpSubtitle;

  /// No description provided for @signUpHeroTagline.
  ///
  /// In en, this message translates to:
  /// **'Curated stays, booked in a minute.'**
  String get signUpHeroTagline;

  /// No description provided for @signUpHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Save favorite hillside tents, overwater villas, and boutique hotels with transparent pricing and 24/7 support.'**
  String get signUpHeroBody;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get fullNameHint;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Create a strong password'**
  String get passwordHint;

  /// No description provided for @passwordRuleMinLength.
  ///
  /// In en, this message translates to:
  /// **'6+ characters'**
  String get passwordRuleMinLength;

  /// No description provided for @passwordRuleLowercase.
  ///
  /// In en, this message translates to:
  /// **'Lowercase'**
  String get passwordRuleLowercase;

  /// No description provided for @passwordRuleUppercase.
  ///
  /// In en, this message translates to:
  /// **'Uppercase'**
  String get passwordRuleUppercase;

  /// No description provided for @passwordRuleDigit.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get passwordRuleDigit;

  /// No description provided for @passwordRuleSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special char'**
  String get passwordRuleSpecial;

  /// No description provided for @nameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get nameRequiredError;

  /// No description provided for @emailRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get emailRequiredError;

  /// No description provided for @emailInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalidError;

  /// No description provided for @passwordRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequiredError;

  /// No description provided for @passwordInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Meet all password requirements above.'**
  String get passwordInvalidError;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back. Sign in to view your wishlist and bookings.'**
  String get signInSubtitle;

  /// No description provided for @signInSecurityNote.
  ///
  /// In en, this message translates to:
  /// **'Your session and saved credentials are encrypted on device.'**
  String get signInSecurityNote;

  /// No description provided for @loggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging in...'**
  String get loggingIn;

  /// No description provided for @signInHeroTagline.
  ///
  /// In en, this message translates to:
  /// **'Pick up right where you left off.'**
  String get signInHeroTagline;

  /// No description provided for @signInHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Access saved villas, upcoming reservations, and instant messaging with hosts.'**
  String get signInHeroBody;

  /// No description provided for @signInBookingContextChip.
  ///
  /// In en, this message translates to:
  /// **'Log in to continue booking'**
  String get signInBookingContextChip;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @newHerePrompt.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get newHerePrompt;

  /// No description provided for @signUpAction.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUpAction;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get contactSupport;

  /// Error notification shown when signing in to a disabled account
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled. Contact {email} for help.'**
  String disabledAccountSupportMessage(String email);

  /// No description provided for @legalPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the '**
  String get legalPrefix;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get termsOfService;

  /// No description provided for @legalAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get legalAnd;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsTitle;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyTitle;

  /// No description provided for @authBrandTagline.
  ///
  /// In en, this message translates to:
  /// **'Find your next stay'**
  String get authBrandTagline;

  /// No description provided for @authWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get authWelcomeTitle;

  /// No description provided for @authWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in or sign up to save stays and request bookings.'**
  String get authWelcomeSubtitle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get continueWithEmail;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get continueAsGuest;

  /// No description provided for @newToWanderStay.
  ///
  /// In en, this message translates to:
  /// **'New to WanderStay?'**
  String get newToWanderStay;

  /// No description provided for @authHighlightCurated.
  ///
  /// In en, this message translates to:
  /// **'Curated stays'**
  String get authHighlightCurated;

  /// No description provided for @authHighlightPricing.
  ///
  /// In en, this message translates to:
  /// **'Transparent pricing'**
  String get authHighlightPricing;

  /// No description provided for @authHighlightSupport.
  ///
  /// In en, this message translates to:
  /// **'24/7 support'**
  String get authHighlightSupport;

  /// Temporary feedback when tapping a social auth provider before Phase 3 integration
  ///
  /// In en, this message translates to:
  /// **'{provider} sign-in is coming soon.'**
  String socialSignInComingSoon(String provider);

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailSentPrefix.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to'**
  String get verifyEmailSentPrefix;

  /// No description provided for @verifyEmailInstruction.
  ///
  /// In en, this message translates to:
  /// **'Open it, then come back.'**
  String get verifyEmailInstruction;

  /// No description provided for @verifyEmailBookingContextChip.
  ///
  /// In en, this message translates to:
  /// **'Verify to continue booking'**
  String get verifyEmailBookingContextChip;

  /// No description provided for @verifyEmailStatusSent.
  ///
  /// In en, this message translates to:
  /// **'Email sent'**
  String get verifyEmailStatusSent;

  /// No description provided for @verifyEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet. Open the link in the email.'**
  String get verifyEmailNotVerified;

  /// No description provided for @verifyEmailTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait before resending.'**
  String get verifyEmailTooManyRequests;

  /// No description provided for @verifyEmailNetworkError.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your network and try again.'**
  String get verifyEmailNetworkError;

  /// No description provided for @verifyEmailGenericError.
  ///
  /// In en, this message translates to:
  /// **'Could not complete that request right now. Please try again.'**
  String get verifyEmailGenericError;

  /// No description provided for @verifyEmailDiscardFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not switch email right now. Please try again.'**
  String get verifyEmailDiscardFailed;

  /// No description provided for @verifyEmailPrimaryButton.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified'**
  String get verifyEmailPrimaryButton;

  /// No description provided for @verifyEmailCheckingOverlay.
  ///
  /// In en, this message translates to:
  /// **'Checking verification...'**
  String get verifyEmailCheckingOverlay;

  /// No description provided for @verifyEmailResendingOverlay.
  ///
  /// In en, this message translates to:
  /// **'Sending verification email...'**
  String get verifyEmailResendingOverlay;

  /// No description provided for @verifyEmailDiscardingOverlay.
  ///
  /// In en, this message translates to:
  /// **'Updating account...'**
  String get verifyEmailDiscardingOverlay;

  /// No description provided for @verifyEmailResendButton.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get verifyEmailResendButton;

  /// Disabled resend button label showing formatted m:ss countdown
  ///
  /// In en, this message translates to:
  /// **'Resend email ({time})'**
  String verifyEmailResendCooldownButton(String time);

  /// No description provided for @verifyEmailSpamHint.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find it? Check spam.'**
  String get verifyEmailSpamHint;

  /// No description provided for @verifyEmailProminentHint.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get it? Check your spam folder, or use a different email.'**
  String get verifyEmailProminentHint;

  /// No description provided for @continueBrowsing.
  ///
  /// In en, this message translates to:
  /// **'Continue browsing'**
  String get continueBrowsing;

  /// No description provided for @useDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get useDifferentEmail;

  /// No description provided for @discardAccountDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Use a different email?'**
  String get discardAccountDialogTitle;

  /// Confirmation message warning that discarding an unverified account is permanent
  ///
  /// In en, this message translates to:
  /// **'This removes the account for {email}. You can then sign up again with a different email.'**
  String discardAccountDialogBody(String email);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @removeAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove & sign up'**
  String get removeAccountConfirm;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a link to reset it.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @sendingResetLink.
  ///
  /// In en, this message translates to:
  /// **'Sending reset link...'**
  String get sendingResetLink;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// Disabled primary button label showing remaining reset cooldown time
  ///
  /// In en, this message translates to:
  /// **'Send reset link ({time})'**
  String sendResetLinkCooldownButton(String time);

  /// No description provided for @forgotPasswordSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get forgotPasswordSentTitle;

  /// No description provided for @forgotPasswordSentPrefix.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for '**
  String get forgotPasswordSentPrefix;

  /// No description provided for @forgotPasswordSentSuffix.
  ///
  /// In en, this message translates to:
  /// **', we\'ve sent a link to reset your password.'**
  String get forgotPasswordSentSuffix;

  /// No description provided for @tryDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a different email'**
  String get tryDifferentEmail;

  /// No description provided for @backToLogIn.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get backToLogIn;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of WanderStay?'**
  String get signOutDialogTitle;

  /// No description provided for @signOutDialogBody.
  ///
  /// In en, this message translates to:
  /// **'You can log back in at any time.'**
  String get signOutDialogBody;

  /// No description provided for @signOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign out. Try again.'**
  String get signOutFailed;

  /// No description provided for @loginSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Logged in successfully.'**
  String get loginSuccessToast;

  /// No description provided for @signUpSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Account created! Please verify your email.'**
  String get signUpSuccessToast;

  /// No description provided for @resetPasswordSentToast.
  ///
  /// In en, this message translates to:
  /// **'Reset link sent. Check your email.'**
  String get resetPasswordSentToast;

  /// No description provided for @signOutSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Signed out successfully.'**
  String get signOutSuccessToast;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with this email. Log in with email or Google.'**
  String get authErrorEmailAlreadyInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Please choose a stronger password.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorOperationNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is currently unavailable.'**
  String get authErrorOperationNotAllowed;

  /// No description provided for @authErrorAccountExistsWithDifferentCredential.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with this email using a different sign-in method.'**
  String get authErrorAccountExistsWithDifferentCredential;

  /// No description provided for @authErrorCredentialAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This Google account is already linked to another account.'**
  String get authErrorCredentialAlreadyInUse;

  /// No description provided for @authErrorCancelled.
  ///
  /// In en, this message translates to:
  /// **''**
  String get authErrorCancelled;

  /// No description provided for @authErrorProviderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google Sign-In is unavailable on this device.'**
  String get authErrorProviderUnavailable;

  /// No description provided for @authErrorRequiresRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to continue.'**
  String get authErrorRequiresRecentLogin;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Check your connection and try again.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorEmailSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send email right now. Please try again.'**
  String get authErrorEmailSendFailed;

  /// No description provided for @authErrorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'This account could not be found.'**
  String get authErrorUserNotFound;

  /// No description provided for @authErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please try again.'**
  String get authErrorUnknown;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get navSaved;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @legalLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load document.'**
  String get legalLoadError;

  /// No description provided for @routeNotFoundRedirected.
  ///
  /// In en, this message translates to:
  /// **'Page not found. Redirected to Explore.'**
  String get routeNotFoundRedirected;

  /// No description provided for @profileGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to see your profile'**
  String get profileGuestTitle;

  /// No description provided for @profileGuestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bookings and wishlist sync across devices.'**
  String get profileGuestSubtitle;

  /// No description provided for @profileGuestCta.
  ///
  /// In en, this message translates to:
  /// **'Log in or sign up'**
  String get profileGuestCta;

  /// No description provided for @profileEmailVerifiedChip.
  ///
  /// In en, this message translates to:
  /// **'Email verified'**
  String get profileEmailVerifiedChip;

  /// No description provided for @profileEmailUnverifiedChip.
  ///
  /// In en, this message translates to:
  /// **'Email not verified'**
  String get profileEmailUnverifiedChip;

  /// No description provided for @profileVerifyBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Verify your email to request bookings.'**
  String get profileVerifyBannerBody;

  /// No description provided for @profileVerifyAction.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get profileVerifyAction;

  /// No description provided for @profileSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profileSectionPreferences;

  /// No description provided for @profileThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get profileThemeLabel;

  /// No description provided for @themeOptionAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeOptionAuto;

  /// No description provided for @themeOptionLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeOptionLight;

  /// No description provided for @themeOptionDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeOptionDark;

  /// No description provided for @profileLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguageLabel;

  /// No description provided for @languageAutoTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get languageAutoTitle;

  /// Subtitle for system default language option in the language picker sheet
  ///
  /// In en, this message translates to:
  /// **'Follow device language ({language})'**
  String languageAutoSubtitle(String language);

  /// No description provided for @languageSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSheetTitle;

  /// No description provided for @profileSectionLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get profileSectionLegal;

  /// Footer displaying WanderStay semantic app version
  ///
  /// In en, this message translates to:
  /// **'WanderStay v{version}'**
  String appVersionLabel(String version);

  /// Banner shown at top of Sign In when Google sign-in hits account-exists-with-different-credential
  ///
  /// In en, this message translates to:
  /// **'Log in with your password to link Google to {email}.'**
  String pendingLinkBannerMessage(String email);

  /// No description provided for @googleSignInLoading.
  ///
  /// In en, this message translates to:
  /// **'Signing in with Google...'**
  String get googleSignInLoading;

  /// No description provided for @googleSignInSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Signed in with Google.'**
  String get googleSignInSuccessToast;

  /// No description provided for @googleLinkedSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Google account linked!'**
  String get googleLinkedSuccessToast;

  /// No description provided for @googleLinkFailedWarningToast.
  ///
  /// In en, this message translates to:
  /// **'Signed in, but this Google account couldn\'t be linked.'**
  String get googleLinkFailedWarningToast;

  /// No description provided for @profileProviderEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileProviderEmail;

  /// No description provided for @profileProviderGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get profileProviderGoogle;

  /// Error shown when Cloud Firestore rejects profile read/write with permission-denied
  ///
  /// In en, this message translates to:
  /// **'Cloud sync was blocked by server permissions. Contact {email} for help.'**
  String profileSyncPermissionDenied(String email);

  /// No description provided for @profileSyncOffline.
  ///
  /// In en, this message translates to:
  /// **'You appear to be offline. Showing saved profile data.'**
  String get profileSyncOffline;

  /// Error shown when on-device SQLite cache fails
  ///
  /// In en, this message translates to:
  /// **'Could not save profile on this device. Restart the app or contact {email}.'**
  String profileSyncLocalFailed(String email);

  /// Generic cloud profile sync failure message with support contact
  ///
  /// In en, this message translates to:
  /// **'Could not sync your profile right now. Try again or contact {email}.'**
  String profileSyncFailed(String email);

  /// Signed-in Explore header greeting with user first name
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String exploreGreetingNamed(String name);

  /// Guest Explore header greeting
  ///
  /// In en, this message translates to:
  /// **'Find your stay'**
  String get exploreGreetingGuest;

  /// Supporting tagline below Explore greeting
  ///
  /// In en, this message translates to:
  /// **'Curated stays ready for your next trip'**
  String get exploreSubtitle;

  /// Pinned search pill text displaying destination question and selected date window
  ///
  /// In en, this message translates to:
  /// **'Where to? · {dates}'**
  String exploreSearchPlaceholder(String dates);

  /// Accessibility label for the calendar date range button on Explore
  ///
  /// In en, this message translates to:
  /// **'Select check-in and check-out dates'**
  String get exploreSelectDatesSemantic;

  /// Short night count summary inside the date range badge
  ///
  /// In en, this message translates to:
  /// **'{count} nights'**
  String exploreNightsLabel(int count);

  /// Status chip label when OS location resolved user's city
  ///
  /// In en, this message translates to:
  /// **'Current city: {city}'**
  String exploreLocationUsingDevice(String city);

  /// Status chip label when fallback city is active
  ///
  /// In en, this message translates to:
  /// **'Current city: {city}'**
  String exploreLocationFallback(String city);

  /// Action allowing the user to grant device location permission
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get exploreLocationEnableAction;

  /// Subtle info note shown when device location permission is denied or disabled
  ///
  /// In en, this message translates to:
  /// **'Location unavailable. Showing stays in {city}.'**
  String exploreLocationDisabledBanner(String city);

  /// Explore property-type chip for all stays
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get exploreCategoryAll;

  /// Explore property-type chip for hotels
  ///
  /// In en, this message translates to:
  /// **'Hotels'**
  String get exploreCategoryHotels;

  /// Explore property-type chip for villas
  ///
  /// In en, this message translates to:
  /// **'Villas'**
  String get exploreCategoryVillas;

  /// Explore property-type chip for apartments
  ///
  /// In en, this message translates to:
  /// **'Apartments'**
  String get exploreCategoryApartments;

  /// Explore property-type chip for resorts
  ///
  /// In en, this message translates to:
  /// **'Resorts'**
  String get exploreCategoryResorts;

  /// Explore property-type chip for holiday homes
  ///
  /// In en, this message translates to:
  /// **'Holiday homes'**
  String get exploreCategoryHolidayHomes;

  /// Section heading for popular destinations carousel
  ///
  /// In en, this message translates to:
  /// **'Popular destinations'**
  String get exploreSectionDestinations;

  /// Section heading for popularity-sorted featured stays
  ///
  /// In en, this message translates to:
  /// **'Featured stays in {city}'**
  String exploreSectionFeatured(String city);

  /// Section heading for highest guest review score stays
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get exploreSectionTopRated;

  /// Section heading for category-specific stays showcase
  ///
  /// In en, this message translates to:
  /// **'{category} in {city}'**
  String exploreSectionCategory(String category, String city);

  /// Action button opening Search stub filtered to the section
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get exploreSeeAll;

  /// Button label inside per-section failure retry card
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get exploreRetry;

  /// Provenance note shown when Explore sections come from local JSON cache
  ///
  /// In en, this message translates to:
  /// **'Showing saved results · Pull to refresh live prices'**
  String get exploreShowingSavedCache;

  /// Property count caption inside popular destination cards
  ///
  /// In en, this message translates to:
  /// **'{count} properties'**
  String exploreDestinationsCount(int count);

  /// Formatted nightly starting price on stay listing cards
  ///
  /// In en, this message translates to:
  /// **'From {price} / night'**
  String explorePricePerNight(String price);

  /// Compact review volume displayed next to 5-star score
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{(1 review)} other{({count} reviews)}}'**
  String exploreReviewsCount(int count);

  /// Badge text when a listing has zero reviews yet
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get exploreRatingNew;

  /// Empty-state message inside an Explore section
  ///
  /// In en, this message translates to:
  /// **'No stays matched for these dates or category.'**
  String get exploreEmptySection;

  /// Toast feedback after bookmarking a stay
  ///
  /// In en, this message translates to:
  /// **'Added to your wishlist'**
  String get exploreSaveToggleAdded;

  /// Toast feedback after removing a bookmarked stay
  ///
  /// In en, this message translates to:
  /// **'Removed from your wishlist'**
  String get exploreSaveToggleRemoved;

  /// Semantic label on unsaved heart button
  ///
  /// In en, this message translates to:
  /// **'Add {name} to wishlist'**
  String exploreSaveSemanticAdd(String name);

  /// Semantic label on saved heart button
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from wishlist'**
  String exploreSaveSemanticRemove(String name);

  /// Title on guest prompt card at the bottom of Explore
  ///
  /// In en, this message translates to:
  /// **'Log in to save and sync'**
  String get exploreGuestCardTitle;

  /// Body text on guest prompt card at the bottom of Explore
  ///
  /// In en, this message translates to:
  /// **'Keep your favorite stays and trip plans synced across devices.'**
  String get exploreGuestCardBody;

  /// Button text on guest prompt card opening AuthScreen
  ///
  /// In en, this message translates to:
  /// **'Log in or sign up'**
  String get exploreGuestCardAction;

  /// Explore section error message when offline
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and retry.'**
  String get exploreErrorNoConnection;

  /// Explore section error message on timeout
  ///
  /// In en, this message translates to:
  /// **'The request took too long. Tap retry to try again.'**
  String get exploreErrorTimeout;

  /// Explore section error message on HTTP 429 rate limit
  ///
  /// In en, this message translates to:
  /// **'API request quota reached. Wait a moment and retry.'**
  String get exploreErrorRateLimited;

  /// Explore section error message on HTTP 429 rate limit with Retry-After seconds
  ///
  /// In en, this message translates to:
  /// **'API request quota reached. Try again in {seconds} seconds.'**
  String exploreErrorRateLimitedWithRetry(int seconds);

  /// Explore section error message when RAPIDAPI_KEY is missing
  ///
  /// In en, this message translates to:
  /// **'RapidAPI key is not configured for this build.'**
  String get exploreErrorMissingApiKey;

  /// Explore section error message when API key is rejected
  ///
  /// In en, this message translates to:
  /// **'Unable to authenticate with the stays service.'**
  String get exploreErrorUnauthorized;

  /// Explore section error message on HTTP 5xx
  ///
  /// In en, this message translates to:
  /// **'Stays service is temporarily unavailable.'**
  String get exploreErrorServer;

  /// Fallback Explore section error message
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this section right now.'**
  String get exploreErrorUnknown;

  /// AppBar title for Phase 5 Search stub route
  ///
  /// In en, this message translates to:
  /// **'Search stays'**
  String get exploreSearchStubTitle;

  /// Placeholder summary on Search stub screen
  ///
  /// In en, this message translates to:
  /// **'Full filters, map pins, and instant search arrive in Phase 5.'**
  String get exploreSearchStubComingSoon;

  /// AppBar title for Phase 6 Listing Detail stub route
  ///
  /// In en, this message translates to:
  /// **'Stay details'**
  String get listingDetailStubTitle;

  /// Placeholder summary on Listing Detail stub screen
  ///
  /// In en, this message translates to:
  /// **'Full gallery, amenities, availability, and booking flow arrive in Phase 6.'**
  String get listingDetailStubComingSoon;

  /// Blocking overlay message shown while refreshing Explore stays from API
  ///
  /// In en, this message translates to:
  /// **'Fetching new stays...'**
  String get exploreFetchingStays;

  /// Blocking overlay message shown while resolving OS GPS location after tapping Use my location
  ///
  /// In en, this message translates to:
  /// **'Checking your location...'**
  String get exploreCheckingLocation;

  /// Friendly prompt when Location permission is granted but device GPS/Location toggle is OFF
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on your device. Please turn on your device\'s Location setting to find stays near you.'**
  String get exploreLocationTurnOnPrompt;

  /// Friendly prompt when Location permission is permanently denied
  ///
  /// In en, this message translates to:
  /// **'Location access is blocked. Please allow Location permission in Settings to use your current city.'**
  String get exploreLocationPermissionPrompt;

  /// Notice shown when user declines the location permission prompt
  ///
  /// In en, this message translates to:
  /// **'Location permission was not allowed. Showing stays in {city}.'**
  String exploreLocationPermissionDeniedNotice(String city);

  /// Pinned search pill text on Explore without date clutter
  ///
  /// In en, this message translates to:
  /// **'Where to? · Search stays'**
  String get exploreSearchWhereTo;

  /// 3rd Explore section heading when the All category chip is selected
  ///
  /// In en, this message translates to:
  /// **'All stays in {city}'**
  String exploreSectionAllStays(String city);

  /// Empty-state text for Popular destinations when unavailable or rate-limited
  ///
  /// In en, this message translates to:
  /// **'No popular destinations available right now.'**
  String get exploreEmptyDestinations;

  /// Empty-state text for Featured stays when unavailable or rate-limited
  ///
  /// In en, this message translates to:
  /// **'No featured stays available right now.'**
  String get exploreEmptyFeatured;

  /// Empty-state text for Top rated stays when unavailable or rate-limited
  ///
  /// In en, this message translates to:
  /// **'No top rated stays available right now.'**
  String get exploreEmptyTopRated;

  /// Empty-state text for the chip-filtered stays section when unavailable or rate-limited
  ///
  /// In en, this message translates to:
  /// **'No stays available in this category right now.'**
  String get exploreEmptyCategoryStays;

  /// Placeholder text inside the Search destination input
  ///
  /// In en, this message translates to:
  /// **'Where to? City, area, or stay'**
  String get searchDestinationHint;

  /// Tooltip for clearing the search destination field
  ///
  /// In en, this message translates to:
  /// **'Clear destination'**
  String get searchClearTooltip;

  /// Heading for recent search suggestions overlay
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecentTitle;

  /// Heading for live destination autocomplete overlay
  ///
  /// In en, this message translates to:
  /// **'Matching places'**
  String get searchSuggestionsTitle;

  /// Result count shown in the Search toolbar
  ///
  /// In en, this message translates to:
  /// **'{count} stays available'**
  String searchAvailableCount(int count);

  /// Tooltip for the Filter icon button
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get searchFilterTooltip;

  /// Default sort dropdown label
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get searchSortDefault;

  /// Heading for the Search filter bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Filter stays'**
  String get searchFilterSheetTitle;

  /// Room quantity stepper label inside filter sheet
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get searchFilterRoomsLabel;

  /// Room count label
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 room} other{{count} rooms}}'**
  String searchFilterRoomsCount(int count);

  /// Adults quantity stepper label inside filter sheet
  ///
  /// In en, this message translates to:
  /// **'Adults'**
  String get searchFilterAdultsLabel;

  /// Adult count label
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 adult} other{{count} adults}}'**
  String searchFilterAdultsCount(int count);

  /// Arrival and departure date picker label inside filter sheet
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get searchFilterDatesLabel;

  /// Price range slider label inside filter sheet
  ///
  /// In en, this message translates to:
  /// **'Budget range'**
  String get searchFilterPriceLabel;

  /// Guest review rating filter label
  ///
  /// In en, this message translates to:
  /// **'Guest review score'**
  String get searchFilterRatingLabel;

  /// Popular filters section label
  ///
  /// In en, this message translates to:
  /// **'Popular filters'**
  String get searchFilterPopularLabel;

  /// Button to reset active search filters
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get searchFilterReset;

  /// Button to apply active search filters
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get searchFilterApply;

  /// Footer shown after all search result pages are loaded
  ///
  /// In en, this message translates to:
  /// **'You have reached the end of the results'**
  String get searchEndOfResults;

  /// Empty-state message when filters exclude all stays
  ///
  /// In en, this message translates to:
  /// **'No stays match your selected filters. Try adjusting price, category, or dates.'**
  String get searchEmptyFiltered;

  /// Empty-state message when destination search returns zero stays
  ///
  /// In en, this message translates to:
  /// **'No stays found for this destination and dates.'**
  String get searchEmptyDefault;

  /// CTA button in empty filtered state
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get searchResetFiltersAction;

  /// Semantic label and tooltip for map pin button
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get searchShowOnMap;

  /// Empty state when selected category has no stays in the destination
  ///
  /// In en, this message translates to:
  /// **'No {category} in {city}'**
  String searchEmptyCategory(String category, String city);

  /// Primary action resetting category filter to All
  ///
  /// In en, this message translates to:
  /// **'Show all categories'**
  String get searchShowAllCategories;

  /// Empty state when both rating and max price filters exclude all stays
  ///
  /// In en, this message translates to:
  /// **'No stays with {rating} under {price}'**
  String searchEmptyRatingAndPrice(String rating, String price);

  /// Empty state when rating filter excludes all stays
  ///
  /// In en, this message translates to:
  /// **'No stays with {rating}'**
  String searchEmptyRatingOnly(String rating);

  /// Empty state when max price filter excludes all stays
  ///
  /// In en, this message translates to:
  /// **'No stays under {price}'**
  String searchEmptyPriceOnly(String price);

  /// Primary action clearing rating and price filters
  ///
  /// In en, this message translates to:
  /// **'Clear rating and price'**
  String get searchClearRatingAndPrice;

  /// Empty state when destination has zero stays
  ///
  /// In en, this message translates to:
  /// **'No stays in {city} yet'**
  String searchEmptyDestination(String city);

  /// Primary action focusing destination input when destination has no stays
  ///
  /// In en, this message translates to:
  /// **'Choose another destination'**
  String get searchChooseAnotherDestination;

  /// Total stay count label shown in the Stays Section header
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stay} other{{count} stays}}'**
  String exploreSectionStaysCount(int count);

  /// Total destination count label shown in the Destinations Grid header
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 destination} other{{count} destinations}}'**
  String exploreDestinationsSummaryCount(int count);

  /// Full-screen error headline when there is no internet connection
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get exploreErrorTitleOffline;

  /// Full-screen error body when there is no internet connection
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get exploreErrorBodyOffline;

  /// Full-screen error headline when a network request times out
  ///
  /// In en, this message translates to:
  /// **'Request timed out'**
  String get exploreErrorTitleTimeout;

  /// Full-screen error body when a network request times out
  ///
  /// In en, this message translates to:
  /// **'This took longer than expected. Please try again.'**
  String get exploreErrorBodyTimeout;

  /// Full-screen error headline when rate-limited (HTTP 429)
  ///
  /// In en, this message translates to:
  /// **'Too many requests'**
  String get exploreErrorTitleRateLimited;

  /// Full-screen error body when rate-limited without Retry-After
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment before searching again.'**
  String get exploreErrorBodyRateLimited;

  /// Full-screen error body when rate-limited with Retry-After seconds
  ///
  /// In en, this message translates to:
  /// **'Please wait {seconds} seconds before trying again.'**
  String exploreErrorBodyRateLimitedWithRetry(int seconds);

  /// Full-screen error headline for server or unexpected errors
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get exploreErrorTitleGeneric;

  /// Full-screen error body for server or unexpected errors
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load stays right now. Please try again.'**
  String get exploreErrorBodyGeneric;

  /// Status text shown in the Search toolbar while results are loading
  ///
  /// In en, this message translates to:
  /// **'Searching stays...'**
  String get searchToolbarLoading;

  /// Status text shown in the Search toolbar when an error occurs
  ///
  /// In en, this message translates to:
  /// **'Results unavailable'**
  String get searchToolbarUnavailable;

  /// Headline when tapped stay ID is not present in cached getHotelDetails data
  ///
  /// In en, this message translates to:
  /// **'Stay details unavailable'**
  String get detailNotAvailableTitle;

  /// Body message when tapped stay ID is absent from cached getHotelDetails data
  ///
  /// In en, this message translates to:
  /// **'This stay\'s details aren\'t available right now. Please try another property or check back later.'**
  String get detailNotAvailableBody;

  /// Button label returning to previous screen when stay details are unavailable
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get detailGoBack;

  /// Single merged section title for property highlights and popular amenities
  ///
  /// In en, this message translates to:
  /// **'Amenities & highlights'**
  String get detailAmenitiesHighlightsTitle;

  /// Button expanding the full list of amenities
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String detailShowAllAmenities(int count);

  /// Button collapsing the expanded amenities list
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get detailShowLessAmenities;

  /// Section title for room description and bed configuration
  ///
  /// In en, this message translates to:
  /// **'Room & stay details'**
  String get detailRoomOptionsTitle;

  /// Section title for cancellation, prepayment, and check-in notes
  ///
  /// In en, this message translates to:
  /// **'Policies & important info'**
  String get detailPoliciesTitle;

  /// Badge label when room block supports free cancellation
  ///
  /// In en, this message translates to:
  /// **'Free cancellation'**
  String get detailFreeCancellation;

  /// Badge label when room block is non-refundable
  ///
  /// In en, this message translates to:
  /// **'Non-refundable'**
  String get detailNonRefundable;

  /// Availability pill showing remaining room count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Only 1 room left} other{{count} rooms available}}'**
  String detailRoomsLeft(int count);

  /// Badge shown when soldout == 1
  ///
  /// In en, this message translates to:
  /// **'Currently sold out'**
  String get detailSoldOut;

  /// Maximum occupancy label inside room details
  ///
  /// In en, this message translates to:
  /// **'Up to {count, plural, =1{1 guest} other{{count} guests}}'**
  String detailMaxGuests(int count);

  /// Room surface area label in square meters
  ///
  /// In en, this message translates to:
  /// **'{size} m²'**
  String detailRoomSize(int size);

  /// Distance from city center caption below property address
  ///
  /// In en, this message translates to:
  /// **'{distance} km from city center'**
  String detailDistanceFromCenter(String distance);

  /// Primary sticky bottom CTA button on Stay Detail screen
  ///
  /// In en, this message translates to:
  /// **'Add stay'**
  String get detailBookStay;

  /// Localized taxes and extra charges subtitle in sticky bottom bar
  ///
  /// In en, this message translates to:
  /// **'+{price} taxes and charges'**
  String detailTaxesAndCharges(String price);

  /// Label for Wishlist button in Stay Detail action bar
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get detailActionWishlist;

  /// Label for Wishlist button when stay is already saved
  ///
  /// In en, this message translates to:
  /// **'Wishlisted'**
  String get detailActionSaved;

  /// Label for Checkout button in Stay Detail action bar
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get detailActionCheckout;

  /// Label for Share button in Stay Detail action bar
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get detailActionShare;

  /// Confirmation snackbar after copying stay share summary
  ///
  /// In en, this message translates to:
  /// **'Stay details copied to share.'**
  String get detailShareCopied;

  /// Text shared via the native OS share sheet for a stay
  ///
  /// In en, this message translates to:
  /// **'Check out {name} ({location}) on WanderStay:\n{url}'**
  String detailShareMessage(String name, String location, String url);

  /// Error toast when invoking the OS share sheet fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the share sheet right now.'**
  String get detailShareFailed;

  /// Section label next to the room quantity stepper on Stay Detail
  ///
  /// In en, this message translates to:
  /// **'Room quantity'**
  String get detailRoomQuantity;

  /// Selected room count label inside the Room quantity stepper
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 room} other{{count} rooms}}'**
  String detailRoomCountBadge(int count);

  /// Review volume displayed next to a review icon when no star rating is available
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 guest review} other{{count} guest reviews}}'**
  String detailGuestReviewsCount(int count);

  /// Primary price line in sticky bottom bar when multiple rooms or nights are selected
  ///
  /// In en, this message translates to:
  /// **'From {price} total ({rooms, plural, =1{1 room} other{{rooms} rooms}} · {nights, plural, =1{1 night} other{{nights} nights}})'**
  String detailTotalForStayWithRooms(String price, int rooms, int nights);

  /// Toast shown when tapping Book stay before Booking phase
  ///
  /// In en, this message translates to:
  /// **'Booking summary arrives in the next phase.'**
  String get detailBookingComingSoon;

  /// Toast shown when tapping the location row before Map phase
  ///
  /// In en, this message translates to:
  /// **'Interactive map view arrives in a future phase.'**
  String get detailMapComingSoon;

  /// Badge when is_genius_deal == 1
  ///
  /// In en, this message translates to:
  /// **'Genius deal'**
  String get detailGeniusDeal;

  /// Photo gallery counter badge
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String detailPhotoCounter(int current, int total);

  /// Explore cache-mode subsection listing stays that have matching getHotelDetails data
  ///
  /// In en, this message translates to:
  /// **'Stays with details'**
  String get exploreSectionDetailPreview;

  /// Empty-state text for the stays-with-details preview subsection
  ///
  /// In en, this message translates to:
  /// **'No stays with cached details available.'**
  String get exploreEmptyDetailPreview;

  /// Availability badge when sold out or 0 rooms remain
  ///
  /// In en, this message translates to:
  /// **'All rooms booked'**
  String get detailAllRoomsBooked;

  /// Urgency badge when exactly 1 room remains
  ///
  /// In en, this message translates to:
  /// **'Only 1 room left!'**
  String get detailLastRoomAvailable;

  /// Urgency badge when 2 to 4 rooms remain
  ///
  /// In en, this message translates to:
  /// **'Hurry, {count} rooms left'**
  String detailFewRoomsLeft(int count);

  /// Subtitle under Room Quantity showing maximum bookable rooms
  ///
  /// In en, this message translates to:
  /// **'Up to {count, plural, =1{1 room} other{{count} rooms}} available'**
  String detailMaxRoomsAvailable(int count);

  /// App bar header title for the Saved tab
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get savedTitle;

  /// Count label showing total saved stays
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stay} other{{count} stays}}'**
  String savedCount(int count);

  /// Banner message shown to guests inside the Saved tab
  ///
  /// In en, this message translates to:
  /// **'Stored on this device. Log in to sync your wishlist.'**
  String get savedGuestBannerMessage;

  /// CTA button in guest banner on Saved tab
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get savedGuestBannerAction;

  /// Banner shown to signed-in users when Firestore serves cached data offline
  ///
  /// In en, this message translates to:
  /// **'Offline — changes will sync when you\'re back online.'**
  String get savedOfflineBanner;

  /// Toast when Firestore rejects wishlist sync
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync your wishlist due to account permissions.'**
  String get savedSyncErrorPermission;

  /// Toast when wishlist sync is temporarily offline
  ///
  /// In en, this message translates to:
  /// **'Offline — wishlist changes will sync later.'**
  String get savedSyncErrorOffline;

  /// Fallback toast for unexpected wishlist sync failures
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync your wishlist right now.'**
  String get savedSyncErrorGeneric;

  /// Empty state headline on the Saved tab
  ///
  /// In en, this message translates to:
  /// **'Your wishlist is empty'**
  String get savedEmptyTitle;

  /// Empty state helper text on the Saved tab
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on any stay to keep track of places you love.'**
  String get savedEmptySubtitle;

  /// Primary CTA in Saved empty state switching to Explore
  ///
  /// In en, this message translates to:
  /// **'Explore stays'**
  String get savedEmptyCta;

  /// Muted cached nightly price label on Saved stay cards
  ///
  /// In en, this message translates to:
  /// **'Last seen {price} / night'**
  String savedLastSeenPrice(String price);

  /// Confirmation dialog title when un-hearting a saved stay
  ///
  /// In en, this message translates to:
  /// **'Remove from wishlist?'**
  String get savedRemoveDialogTitle;

  /// Confirmation dialog body when un-hearting a saved stay
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from your wishlist?'**
  String savedRemoveDialogMessage(String name);

  /// Confirm button label in remove saved stay dialog
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get savedRemoveDialogConfirm;

  /// Action button on Saved toast switching to the Saved tab
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get savedActionView;

  /// Action button restoring a just-removed saved stay
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get savedActionUndo;

  /// Snackbar text shown after instant removal inside the Saved tab
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String savedRemovedWithUndo(String name);

  /// Tooltip and semantic label for deleting the entire wishlist
  ///
  /// In en, this message translates to:
  /// **'Clear wishlist'**
  String get wishlistClearAllTooltip;

  /// Confirmation dialog title when clearing the entire wishlist
  ///
  /// In en, this message translates to:
  /// **'Clear wishlist?'**
  String get wishlistClearDialogTitle;

  /// Confirmation dialog body when clearing the entire wishlist
  ///
  /// In en, this message translates to:
  /// **'Remove all stays from your wishlist? This can\'t be undone.'**
  String get wishlistClearDialogMessage;

  /// Confirm button label in the clear wishlist dialog
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get wishlistClearDialogConfirm;

  /// Confirmation toast shown after clearing the entire wishlist
  ///
  /// In en, this message translates to:
  /// **'Wishlist cleared'**
  String get wishlistClearedToast;

  /// Title shown on Cart screen and Profile cart entry
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cartTitle;

  /// Item count label in Cart header
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stay} other{{count} stays}}'**
  String cartCount(int count);

  /// Accessibility label for top-right Cart icon button
  ///
  /// In en, this message translates to:
  /// **'Open cart'**
  String get cartIconSemantic;

  /// Headline on Cart screen for guest users
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your cart'**
  String get cartGuestTitle;

  /// Helper copy on Cart screen for guest users
  ///
  /// In en, this message translates to:
  /// **'Keep track of stays you\'re ready to book across your devices.'**
  String get cartGuestSubtitle;

  /// Primary CTA button on guest Cart screen and sign-in bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get cartGuestSignInCta;

  /// Title for the bottom sheet shown when a guest taps a gated cart action
  ///
  /// In en, this message translates to:
  /// **'Sign in to use Cart'**
  String get cartSheetTitle;

  /// Body copy for the guest cart sign-in bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Sign in to save stays in your cart and continue to checkout.'**
  String get cartSheetSubtitle;

  /// Headline on Cart screen when signed-in user has zero items
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmptyTitle;

  /// Helper copy on empty Cart screen
  ///
  /// In en, this message translates to:
  /// **'Add a stay from Explore or Search when you\'re ready to plan your trip.'**
  String get cartEmptySubtitle;

  /// Primary CTA on empty Cart screen
  ///
  /// In en, this message translates to:
  /// **'Explore stays'**
  String get cartEmptyCta;

  /// Offline notice displayed when Firestore serves cached cart items
  ///
  /// In en, this message translates to:
  /// **'Offline — cart changes will sync when you\'re back online.'**
  String get cartOfflineBanner;

  /// Error banner when Firestore denies cart access
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync your cart due to account permissions.'**
  String get cartSyncErrorPermission;

  /// Error message when cart write cannot reach Firestore
  ///
  /// In en, this message translates to:
  /// **'Offline — cart changes will sync later.'**
  String get cartSyncErrorOffline;

  /// Fallback error message for unexpected cart sync failure
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync your cart right now.'**
  String get cartSyncErrorGeneric;

  /// Dialog title confirming removal of one stay from cart
  ///
  /// In en, this message translates to:
  /// **'Remove from cart?'**
  String get cartRemoveDialogTitle;

  /// Dialog body confirming removal of one stay from cart
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from your cart?'**
  String cartRemoveDialogMessage(String name);

  /// Tooltip for remove icon on cart card
  ///
  /// In en, this message translates to:
  /// **'Remove from cart'**
  String get cartRemoveTooltip;

  /// Tooltip for clear cart icon button
  ///
  /// In en, this message translates to:
  /// **'Clear cart'**
  String get cartClearAllTooltip;

  /// Dialog title confirming clearing all items from cart
  ///
  /// In en, this message translates to:
  /// **'Clear cart?'**
  String get cartClearDialogTitle;

  /// Dialog body confirming clearing all items from cart
  ///
  /// In en, this message translates to:
  /// **'Remove all stays from your cart? This can\'t be undone.'**
  String get cartClearDialogMessage;

  /// Toast after clearing the entire cart
  ///
  /// In en, this message translates to:
  /// **'Cart cleared'**
  String get cartClearedToast;

  /// Toast after removing one stay from cart
  ///
  /// In en, this message translates to:
  /// **'Removed from cart'**
  String get cartItemRemovedToast;

  /// Per-stay checkout action button in Cart card
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get cartProceedToCheckout;

  /// Temporary feedback when tapping Checkout before Phase 7.3 checkout is wired
  ///
  /// In en, this message translates to:
  /// **'Checkout for {name} arrives in the next step.'**
  String cartCheckoutComingSoon(String name);

  /// Profile Cart menu subtitle when cart is empty or guest
  ///
  /// In en, this message translates to:
  /// **'Review stays ready to book'**
  String get cartProfileSubtitleEmpty;

  /// Profile Cart menu subtitle showing active item count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stay in cart} other{{count} stays in cart}}'**
  String cartProfileSubtitleCount(int count);

  /// Adult guest count label on a cart stay card
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 guest} other{{count} guests}}'**
  String cartGuestsCount(int count);

  /// Toast shown after adding a stay to the cart from Stay Detail
  ///
  /// In en, this message translates to:
  /// **'Added to your cart'**
  String get detailAddedToCartToast;

  /// Primary bottom bar button label on Stay Detail when stay is already in cart
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get detailViewInCart;

  /// Toast shown when tapping Add stay with identical dates and room quantity already in cart
  ///
  /// In en, this message translates to:
  /// **'This stay is already in your cart'**
  String get detailAlreadyInCartToast;

  /// Toast shown when tapping Add stay updates dates or room quantity for an item already in cart
  ///
  /// In en, this message translates to:
  /// **'Updated in your cart'**
  String get detailUpdatedCartToast;

  /// Text link opening full cancellation and hotel policies on a cart item
  ///
  /// In en, this message translates to:
  /// **'Policy'**
  String get cartPolicyMore;

  /// Title of modal sheet listing full cancellation and policy bullet points
  ///
  /// In en, this message translates to:
  /// **'Cancellation & policies'**
  String get cartPoliciesSheetTitle;

  /// Per-night rate for selected rooms in cart card
  ///
  /// In en, this message translates to:
  /// **'{price} / night'**
  String cartNightlyRate(String price);

  /// Human-readable date range within the same month and year
  ///
  /// In en, this message translates to:
  /// **'{startDay} to {endDay} {month}, {year}'**
  String cartDateRangeSameMonth(
      int startDay, int endDay, String month, int year);

  /// Human-readable date range spanning different months or years
  ///
  /// In en, this message translates to:
  /// **'{startDay} {startMonth} {startYear} to {endDay} {endMonth} {endYear}'**
  String cartDateRangeCrossMonth(int startDay, String startMonth, int startYear,
      int endDay, String endMonth, int endYear);

  /// Compact stays and rooms count shown below grand total in Cart bottom bar
  ///
  /// In en, this message translates to:
  /// **'{stays, plural, =1{1 stay} other{{stays} stays}} · {rooms, plural, =1{1 room} other{{rooms} rooms}}'**
  String cartGrandTotalSummary(int stays, int rooms);

  /// Grand total label in Cart bottom bar including taxes and charges
  ///
  /// In en, this message translates to:
  /// **'Total Booking Price : {price}'**
  String cartTotalBookingPrice(String price);

  /// Tax breakdown note shown when taxes are included in stay/cart total
  ///
  /// In en, this message translates to:
  /// **'Includes {price} taxes & charges'**
  String cartTaxesIncluded(String price);

  /// Label next to room quantity stepper inside a cart card
  ///
  /// In en, this message translates to:
  /// **'Room quantity'**
  String get cartRoomsLabel;

  /// Date range paired with night count on a cart stay card
  ///
  /// In en, this message translates to:
  /// **'{dateRange} · {nights, plural, =1{1 night} other{{nights} nights}}'**
  String cartDateWithNights(String dateRange, int nights);

  /// Left label inside the tonal price footer strip of a cart card
  ///
  /// In en, this message translates to:
  /// **'Stay total · {nights, plural, =1{1 night} other{{nights} nights}}'**
  String cartStayTotalNights(int nights);

  /// Compact tax inclusion line shown under card total price in Cart
  ///
  /// In en, this message translates to:
  /// **'Incl. {price} taxes & charges'**
  String cartInclTaxes(String price);

  /// Grand total label in Cart bottom bar
  ///
  /// In en, this message translates to:
  /// **'Total Prices : {price}'**
  String cartTotalPrices(String price);

  /// Stays count and tax inclusion subtext in Cart bottom bar
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stay} other{{count} stays}} · Incl. taxes & charges'**
  String cartStaysWithTaxesSummary(int count);

  /// Validation error when required phone number field on checkout is blank
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number.'**
  String get phoneRequiredError;

  /// Validation error when entered phone number does not have 7 to 15 digits
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number (7–15 digits).'**
  String get phoneInvalidError;

  /// Top bar heading on CheckoutScreen
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutTitle;

  /// Section title above selected stay card(s) on CheckoutScreen
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your stay} other{Your stays ({count})}}'**
  String checkoutStaysSummaryTitle(int count);

  /// Section title above editable guest contact form on CheckoutScreen
  ///
  /// In en, this message translates to:
  /// **'Guest details'**
  String get checkoutGuestSectionTitle;

  /// Helper copy under Guest details heading
  ///
  /// In en, this message translates to:
  /// **'Prefilled from your account. Phone number is required so the property can reach you.'**
  String get checkoutGuestSectionSubtitle;

  /// Text field label for guest phone number on CheckoutScreen
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get checkoutPhoneLabel;

  /// Example phone placeholder in guest details form
  ///
  /// In en, this message translates to:
  /// **'+91 98765 43210'**
  String get checkoutPhoneHint;

  /// Title above room subtotal, taxes, and total payable
  ///
  /// In en, this message translates to:
  /// **'Price breakdown'**
  String get checkoutPriceSummaryTitle;

  /// Row label for total rooms count in checkout price breakdown
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get checkoutRoomsLabel;

  /// Row label for total nights count in checkout price breakdown
  ///
  /// In en, this message translates to:
  /// **'Nights'**
  String get checkoutNightsLabel;

  /// Formatted nights count value in checkout price breakdown
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 night} other{{count} nights}}'**
  String checkoutNightsValue(int count);

  /// Pre-tax room price line item in Checkout price breakdown
  ///
  /// In en, this message translates to:
  /// **'Room subtotal'**
  String get checkoutSubtotalLabel;

  /// Taxes & charges line item in Checkout price breakdown
  ///
  /// In en, this message translates to:
  /// **'Taxes & charges'**
  String get checkoutTaxesLabel;

  /// Final grand total row in Checkout price breakdown and sticky bar
  ///
  /// In en, this message translates to:
  /// **'Total payable'**
  String get checkoutTotalPayableLabel;

  /// Action button to re-check current stay prices before payment
  ///
  /// In en, this message translates to:
  /// **'Refresh rate'**
  String get checkoutRecheckButton;

  /// Banner message while CheckoutBloc verifies live/cached stay pricing
  ///
  /// In en, this message translates to:
  /// **'Verifying latest stay prices...'**
  String get checkoutRecheckingBanner;

  /// Status pill when pre-payment price check matches snapshot total
  ///
  /// In en, this message translates to:
  /// **'Rates verified'**
  String get checkoutPriceVerifiedBadge;

  /// Notice when refreshed stay rate differs from earlier snapshot
  ///
  /// In en, this message translates to:
  /// **'Latest rate refreshed ({price}).'**
  String checkoutPriceUpdatedBanner(String price);

  /// Non-blocking note when live/cached price refresh fails and snapshot pricing is kept
  ///
  /// In en, this message translates to:
  /// **'Showing saved stay pricing (live rate check unavailable right now).'**
  String get checkoutPriceRecheckOfflineNote;

  /// Primary CTA button in Checkout bottom bar
  ///
  /// In en, this message translates to:
  /// **'Book & Pay'**
  String get checkoutProceedToPayment;

  /// Top bar heading on placeholder payment screen
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get checkoutPaymentTitle;

  /// Headline on placeholder payment step navigated to from Checkout
  ///
  /// In en, this message translates to:
  /// **'Ready for payment'**
  String get checkoutPaymentStubHeadline;

  /// Helper copy explaining payment processing comes next
  ///
  /// In en, this message translates to:
  /// **'Payment processing and booking confirmation arrive in the next phase.'**
  String get checkoutPaymentStubSubtitle;

  /// Contact summary displayed on placeholder payment screen
  ///
  /// In en, this message translates to:
  /// **'Guest contact: {name} · {phone}'**
  String checkoutPaymentGuestSummary(String name, String phone);

  /// Button returning from placeholder payment UI back to Checkout
  ///
  /// In en, this message translates to:
  /// **'Back to checkout'**
  String get checkoutPaymentBackButton;

  /// Blocking overlay text while creating Razorpay order on backend
  ///
  /// In en, this message translates to:
  /// **'Processing payment...'**
  String get paymentCreatingOrderOverlay;

  /// Blocking overlay text while opening or awaiting Razorpay checkout
  ///
  /// In en, this message translates to:
  /// **'Opening Razorpay...'**
  String get paymentProcessingOverlay;

  /// Blocking overlay text while verifying Razorpay signature on backend
  ///
  /// In en, this message translates to:
  /// **'Verifying payment...'**
  String get paymentVerifyingOverlay;

  /// Blocking overlay text while writing booking & clearing cart
  ///
  /// In en, this message translates to:
  /// **'Confirming booking...'**
  String get paymentConfirmingOverlay;

  /// Headline inside centered initial payment box
  ///
  /// In en, this message translates to:
  /// **'Ready to pay'**
  String get paymentReviewTitle;

  /// Subtitle inside centered initial payment box
  ///
  /// In en, this message translates to:
  /// **'Review your stay total and select a payment method powered by Razorpay.'**
  String get paymentReviewSubtitle;

  /// Uppercase total label inside payment & confirmation box
  ///
  /// In en, this message translates to:
  /// **'TOTAL'**
  String get paymentTotalLabel;

  /// Tax note below big total in initial payment box
  ///
  /// In en, this message translates to:
  /// **'Includes {taxes} taxes & charges'**
  String paymentTaxesIncludedLine(String taxes);

  /// Tax and payment method subtitle inside confirmed booking box
  ///
  /// In en, this message translates to:
  /// **'Includes {taxes} taxes & charges\nPaid with {method}'**
  String paymentPaidWithMethod(String taxes, String method);

  /// First column header in payment confirmation box
  ///
  /// In en, this message translates to:
  /// **'DATES'**
  String get paymentColumnDates;

  /// Second column header in payment confirmation box
  ///
  /// In en, this message translates to:
  /// **'STAY'**
  String get paymentColumnStay;

  /// Third column header in payment confirmation box
  ///
  /// In en, this message translates to:
  /// **'GUESTS'**
  String get paymentColumnGuests;

  /// Compact stay count label when multiple cart stays are paid together
  ///
  /// In en, this message translates to:
  /// **'{count} stays'**
  String paymentMultiStayCount(int count);

  /// Primary button opening Razorpay payment methods bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Confirm & Pay'**
  String get paymentReadyToPayButton;

  /// Row label for guest full name inside payment summary card
  ///
  /// In en, this message translates to:
  /// **'Guest Name'**
  String get paymentGuestNameLabel;

  /// Row label for guest phone number inside payment summary card
  ///
  /// In en, this message translates to:
  /// **'Guest Phone No'**
  String get paymentGuestPhoneLabel;

  /// Row label for total number of stays inside payment summary card
  ///
  /// In en, this message translates to:
  /// **'No. of Stays'**
  String get paymentStaysCountLabel;

  /// Formatted stay count inside payment summary card
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stay} other{{count} stays}}'**
  String paymentStayCountValue(int count);

  /// Localized error toast when Razorpay returns no_payment_methods
  ///
  /// In en, this message translates to:
  /// **'This payment method is not available for the selected currency. Please choose another option.'**
  String get paymentNoMethodsAvailableError;

  /// Header inside payment methods bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Bill total: {amount}'**
  String paymentBillTotalHeader(String amount);

  /// Unified UPI payment section title inside Razorpay methods sheet
  ///
  /// In en, this message translates to:
  /// **'UPI Pay'**
  String get paymentSheetCategoryUpi;

  /// Primary UPI option title inside Razorpay methods sheet
  ///
  /// In en, this message translates to:
  /// **'Pay via UPI'**
  String get paymentMethodUpiPayTitle;

  /// Fallback subtitle under Pay via UPI when no UPI app is detected
  ///
  /// In en, this message translates to:
  /// **'Pay via any UPI app or enter UPI ID'**
  String get paymentMethodUpiPaySubtitle;

  /// Micro-label above detected installed UPI app badges
  ///
  /// In en, this message translates to:
  /// **'Pay via your installed UPI Apps'**
  String get paymentUpiInstalledLabel;

  /// Warning shown inside UPI Pay card when booking exceeds NPCI 1 lakh UPI limit
  ///
  /// In en, this message translates to:
  /// **'UPI is unavailable for {amount}. Please use Cards or Netbanking.'**
  String paymentUpiLimitExceededNote(String amount);

  /// Credit & debit card payment methods section title
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get paymentSheetCategoryCards;

  /// Digital wallets payment methods section title
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get paymentSheetCategoryWallets;

  /// Pay on delivery payment section title
  ///
  /// In en, this message translates to:
  /// **'Pay On Delivery'**
  String get paymentSheetCategoryPayOnDelivery;

  /// Pay on delivery row title
  ///
  /// In en, this message translates to:
  /// **'Pay on Delivery'**
  String get paymentMethodPayOnDeliveryTitle;

  /// Notice shown when cash booking is unavailable
  ///
  /// In en, this message translates to:
  /// **'Booking on cash is not available for more than \$500.'**
  String get paymentMethodPayOnDeliveryUnavailableNote;

  /// Netbanking section title
  ///
  /// In en, this message translates to:
  /// **'Netbanking'**
  String get paymentSheetCategoryNetbanking;

  /// Card payment option inside Razorpay sheet
  ///
  /// In en, this message translates to:
  /// **'Credit or debit card'**
  String get paymentMethodCardTitle;

  /// Subtitle for Credit or debit card option
  ///
  /// In en, this message translates to:
  /// **'Visa, Mastercard & RuPay'**
  String get paymentMethodCardSubtitle;

  /// Single wallets row title
  ///
  /// In en, this message translates to:
  /// **'Digital wallets'**
  String get paymentMethodWalletsTitle;

  /// Supported wallets subtitle
  ///
  /// In en, this message translates to:
  /// **'Amazon Pay, Mobikwik & more'**
  String get paymentMethodWalletsSubtitle;

  /// Netbanking option title
  ///
  /// In en, this message translates to:
  /// **'Netbanking'**
  String get paymentMethodNetbankingTitle;

  /// Subtitle for Netbanking option
  ///
  /// In en, this message translates to:
  /// **'All major Indian banks supported'**
  String get paymentMethodNetbankingSubtitle;

  /// Trailing action label on non-UPI payment options
  ///
  /// In en, this message translates to:
  /// **'PAY'**
  String get paymentSheetActionPay;

  /// Banner message shown when user dismisses Razorpay checkout
  ///
  /// In en, this message translates to:
  /// **'Payment was cancelled. No booking was created and your stay remains in the cart.'**
  String get paymentCancelledMessage;

  /// Fallback error banner message shown when Razorpay checkout fails
  ///
  /// In en, this message translates to:
  /// **'Payment could not be completed. No booking was created and your stay remains in the cart.'**
  String get paymentFailedMessage;

  /// Configuration message shown when RAZORPAY_KEY_ID is empty
  ///
  /// In en, this message translates to:
  /// **'Razorpay Key ID is not configured. Add RAZORPAY_KEY_ID to your local .env file and build with --dart-define-from-file=.env.'**
  String get paymentMissingKeyError;

  /// Configuration message shown when PAYMENT_API_BASE_URL is empty
  ///
  /// In en, this message translates to:
  /// **'Payment verification server URL is not configured. Deploy payment_backend to Vercel or Render and set PAYMENT_API_BASE_URL in your local .env.'**
  String get paymentMissingBackendUrlError;

  /// Error toast when Booking Profile was deleted before payment
  ///
  /// In en, this message translates to:
  /// **'Your booking profile is missing or incomplete. Please update it to continue.'**
  String get paymentMissingProfileError;

  /// Headline on confirmation state after payment & batch save succeed
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed!'**
  String get bookingConfirmedTitle;

  /// Subtitle on confirmation state after cloud commit succeeds
  ///
  /// In en, this message translates to:
  /// **'Your reservation is confirmed. Safe travels with WanderStay!'**
  String get bookingConfirmedSubtitle;

  /// Headline when payment succeeded but cloud write was queued locally
  ///
  /// In en, this message translates to:
  /// **'Payment received — confirming soon'**
  String get bookingPendingSyncTitle;

  /// Reassurance message explaining pending booking reconciliation
  ///
  /// In en, this message translates to:
  /// **'We received your payment and saved your booking offline. It will finish syncing automatically when connected—you will not be charged twice.'**
  String get bookingPendingSyncSubtitle;

  /// Booking ID reference pill on confirmation screen
  ///
  /// In en, this message translates to:
  /// **'Booking ID: {attemptId}'**
  String bookingAttemptIdLabel(String attemptId);

  /// Success snackbar displayed with Booking ID upon confirmation
  ///
  /// In en, this message translates to:
  /// **'Your WanderStay booking is confirmed.\nBooking ID: {bookingId}'**
  String bookingConfirmedToast(String bookingId);

  /// Toast shown after copying Booking ID from confirmation snackbar
  ///
  /// In en, this message translates to:
  /// **'Booking ID copied'**
  String get bookingIdCopiedToast;

  /// Action on confirmation screen returning to Explore root
  ///
  /// In en, this message translates to:
  /// **'Explore stays'**
  String get bookingExploreAction;

  /// Action on confirmation screen navigating to My trips under Profile
  ///
  /// In en, this message translates to:
  /// **'View my trips'**
  String get bookingViewTripsAction;

  /// Title for Trips list row on Profile and Trips screen header
  ///
  /// In en, this message translates to:
  /// **'My trips'**
  String get tripsTitle;

  /// Live trip count subtitle on Profile screen for signed-in users
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No trips yet} =1{1 trip} other{{count} trips}}'**
  String tripsProfileCountSubtitle(int count);

  /// Static subtitle on Profile screen My trips row for guests
  ///
  /// In en, this message translates to:
  /// **'View your booked stays'**
  String get tripsProfileGuestSubtitle;

  /// Guest prompt headline on Trips screen
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your trips'**
  String get tripsGuestTitle;

  /// Guest prompt body on Trips screen
  ///
  /// In en, this message translates to:
  /// **'Your confirmed stays and check-in details appear here once you sign in.'**
  String get tripsGuestSubtitle;

  /// Empty state headline on Trips screen
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get tripsEmptyTitle;

  /// Empty state body on Trips screen
  ///
  /// In en, this message translates to:
  /// **'Book a stay from Explore or Cart and your reservations will appear here.'**
  String get tripsEmptySubtitle;

  /// Confirmed status chip on Trips card
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get tripsStatusConfirmed;

  /// Pending sync chip on Trips card while queued locally
  ///
  /// In en, this message translates to:
  /// **'Syncing confirmation'**
  String get tripsStatusPendingSync;

  /// Error heading when checkout cannot resolve any stay or cart items
  ///
  /// In en, this message translates to:
  /// **'Checkout details unavailable'**
  String get checkoutUnavailableTitle;

  /// Error body when checkout fails to load stay details
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this stay for checkout right now.'**
  String get checkoutUnavailableSubtitle;

  /// Heading and Profile menu title for guest Check-in Profiles
  ///
  /// In en, this message translates to:
  /// **'Booking Profile'**
  String get checkinDetailsTitle;

  /// Subtitle on Profile Check-in Details menu entry
  ///
  /// In en, this message translates to:
  /// **'Manage booking check-in details'**
  String get checkinDetailsProfileSubtitle;

  /// Empty Check-in Details box headline shown first on Checkout
  ///
  /// In en, this message translates to:
  /// **'Guest Verification'**
  String get checkinEmptyHeadline;

  /// Empty Check-in Details box prompt on Checkout
  ///
  /// In en, this message translates to:
  /// **'Save your booking details for check-in verification.'**
  String get checkinEmptySubtitle;

  /// Primary/outlined button opening Check-in Details creation form
  ///
  /// In en, this message translates to:
  /// **'New Booking Profile'**
  String get checkinAddButton;

  /// Action button on Checkout flipping between the 2 saved Check-in Profiles
  ///
  /// In en, this message translates to:
  /// **'Alternate'**
  String get checkinAlternateButton;

  /// Profile slot label in Check-in Profiles list
  ///
  /// In en, this message translates to:
  /// **'Guest profile {index}'**
  String checkinProfileNumber(int index);

  /// Notice when user has saved check-in profiles explaining the 2-profile cap
  ///
  /// In en, this message translates to:
  /// **'{count} of 2 check-in profiles saved. Delete an existing profile to add a different one.'**
  String checkinProfilesLimitNote(int count);

  /// Empty state title inside Check-in Profiles management screen
  ///
  /// In en, this message translates to:
  /// **'No check-in details saved'**
  String get checkinEmptyProfilesTitle;

  /// Empty state description inside Check-in Profiles management screen
  ///
  /// In en, this message translates to:
  /// **'Save up to 2 guest & official ID profiles for faster check-in at your stays.'**
  String get checkinEmptyProfilesSubtitle;

  /// Title when creating a new Booking Profile
  ///
  /// In en, this message translates to:
  /// **'Add Booking Profile'**
  String get checkinFormAddTitle;

  /// Title when updating an existing Booking Profile from Profile screen
  ///
  /// In en, this message translates to:
  /// **'Edit Booking Profile'**
  String get checkinFormEditTitle;

  /// Hint text for 10-digit Indian mobile number input
  ///
  /// In en, this message translates to:
  /// **'9876543210'**
  String get checkinPhoneHint;

  /// Validation error when mobile number is not 10 digits
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number.'**
  String get phoneInvalid10DigitsError;

  /// Input label for Aadhaar, PAN, or Driving Licence number
  ///
  /// In en, this message translates to:
  /// **'Official Government ID number'**
  String get checkinGovtIdLabel;

  /// Placeholder text for Govt ID input
  ///
  /// In en, this message translates to:
  /// **'Enter Aadhaar, PAN, or Driving Licence'**
  String get checkinGovtIdHint;

  /// Input label for 4-digit OTP-style verification PIN
  ///
  /// In en, this message translates to:
  /// **'Verification PIN'**
  String get checkinPinLabel;

  /// Helper explanation beneath 4-digit OTP PIN boxes
  ///
  /// In en, this message translates to:
  /// **'Enter verification PIN code for security and authentication.'**
  String get checkinPinHelper;

  /// Badge confirming a check-in PIN is saved
  ///
  /// In en, this message translates to:
  /// **'PIN configured'**
  String get checkinPinSetBadge;

  /// Badge when Indian resident verification applies
  ///
  /// In en, this message translates to:
  /// **'Resident (India)'**
  String get checkinResidentIndiaBadge;

  /// Badge when foreign visitor passport responsibility applies
  ///
  /// In en, this message translates to:
  /// **'Foreign Visitor'**
  String get checkinForeignVisitorBadge;

  /// Checkbox toggling foreign visitor declaration in Booking Profile form
  ///
  /// In en, this message translates to:
  /// **'Tourist / Visitor / Immigrant / Student'**
  String get checkinForeignVisitorCheckbox;

  /// Concise notice displayed when user selects Tourist/Visitor/Immigrant/Student checkbox
  ///
  /// In en, this message translates to:
  /// **'Passport verification at check-in is mandatory. Failure to verify cancels the booking with a 30% fee.'**
  String get checkinForeignVisitorDisclaimer;

  /// Save CTA button inside Check-in Details form
  ///
  /// In en, this message translates to:
  /// **'Save Details'**
  String get checkinSaveButton;

  /// Loading overlay label while persisting Check-in Profile
  ///
  /// In en, this message translates to:
  /// **'Saving booking profile...'**
  String get checkinSavingOverlay;

  /// Success toast after saving a Check-in Profile
  ///
  /// In en, this message translates to:
  /// **'Check-in details saved'**
  String get checkinSavedToast;

  /// Confirmation dialog title before deleting a Check-in Profile
  ///
  /// In en, this message translates to:
  /// **'Delete check-in details?'**
  String get checkinDeleteDialogTitle;

  /// Confirmation dialog body before deleting a Check-in Profile
  ///
  /// In en, this message translates to:
  /// **'Remove {name}\'s check-in & ID verification details?'**
  String checkinDeleteDialogMessage(String name);

  /// Toast after deleting a Check-in Profile
  ///
  /// In en, this message translates to:
  /// **'Check-in details deleted'**
  String get checkinDeletedToast;

  /// Validation error when Govt ID field is empty
  ///
  /// In en, this message translates to:
  /// **'Enter your official Government ID number.'**
  String get govtIdRequiredError;

  /// Validation error when Govt ID format is invalid
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Government ID (6–20 letters or digits).'**
  String get govtIdInvalidError;

  /// Validation error when Check-in PIN field is empty
  ///
  /// In en, this message translates to:
  /// **'Enter a 4-digit verification PIN.'**
  String get checkinPinRequiredError;

  /// Validation error when Check-in PIN is not 4 digits
  ///
  /// In en, this message translates to:
  /// **'Verification PIN must be 4 digits.'**
  String get checkinPinInvalidError;

  /// Error toast when saving Check-in Profile fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save check-in details right now. Please try again.'**
  String get checkinSaveFailedError;

  /// Note shown on Checkout explaining check-in details cannot be edited during checkout
  ///
  /// In en, this message translates to:
  /// **'Check-in details can be edited or deleted from your Profile.'**
  String get checkinEditBlockedNote;

  /// Subtitle inside Checkout bottom bar when no Check-in Profile is saved yet
  ///
  /// In en, this message translates to:
  /// **'Add check-in details above to continue'**
  String get checkinAddBeforePaymentHint;

  /// Preference toggle title for enabling biometric sign-in
  ///
  /// In en, this message translates to:
  /// **'Biometric Sign-In'**
  String get biometricSignInToggleTitle;

  /// Preference toggle subtitle for biometric sign-in
  ///
  /// In en, this message translates to:
  /// **'Quick sign-in with fingerprint or Face ID'**
  String get biometricSignInToggleSubtitle;

  /// Native OS biometric prompt title
  ///
  /// In en, this message translates to:
  /// **'Sign in to WanderStay'**
  String get biometricPromptTitle;

  /// Native OS biometric prompt subtitle when opting in
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to enable Biometric Sign-In'**
  String get biometricPromptEnableSubtitle;

  /// Native OS biometric prompt subtitle when signing in
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to sign in as {account}'**
  String biometricPromptSignInSubtitle(String account);

  /// Button label for quick biometric login
  ///
  /// In en, this message translates to:
  /// **'USE FINGERPRINT'**
  String get biometricQuickSignInCta;

  /// Success toast when biometric sign-in is turned on
  ///
  /// In en, this message translates to:
  /// **'Biometric Sign-In enabled'**
  String get biometricEnabledToast;

  /// Confirmation toast when biometric sign-in is turned off
  ///
  /// In en, this message translates to:
  /// **'Biometric Sign-In disabled'**
  String get biometricDisabledToast;

  /// Warning shown when device has no enrolled biometrics
  ///
  /// In en, this message translates to:
  /// **'No fingerprint or Face ID is enrolled on this device.'**
  String get biometricNotEnrolledError;

  /// Error shown when biometric hardware is unavailable
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication is unavailable on this device.'**
  String get biometricUnavailableError;

  /// Error shown when OS locks biometric verification
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Biometrics are temporarily locked.'**
  String get biometricLockedOutError;

  /// Warning shown when user cancels the biometric prompt
  ///
  /// In en, this message translates to:
  /// **'Biometric sign-in was cancelled.'**
  String get biometricCancelledNotice;

  /// Error shown when biometric or credential restore fails
  ///
  /// In en, this message translates to:
  /// **'Biometric verification failed. Please sign in manually.'**
  String get biometricFailedError;

  /// Title of password confirmation dialog before enabling biometrics
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get biometricPasswordDialogTitle;

  /// Explanation inside password confirmation dialog for biometric opt-in
  ///
  /// In en, this message translates to:
  /// **'Enter your password once so it can be encrypted securely for Biometric Sign-In.'**
  String get biometricPasswordDialogBody;

  /// Error shown when entered password fails verification for biometric setup
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get biometricPasswordIncorrectError;

  /// Destructive action button label for permanently deleting the user account
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// Confirmation dialog title before permanent account deletion
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountDialogTitle;

  /// Confirmation dialog explanation for permanent account deletion
  ///
  /// In en, this message translates to:
  /// **'This permanently removes your account, wishlist, cart, and Booking Profile. This action cannot be undone.'**
  String get deleteAccountDialogBody;

  /// Destructive confirmation button label inside delete account dialog
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountConfirm;

  /// Blocking loading overlay message while deleting account
  ///
  /// In en, this message translates to:
  /// **'Deleting account...'**
  String get deletingAccountOverlay;

  /// Confirmation snackbar/toast shown after account deletion returns to Explore
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get deleteAccountSuccessToast;

  /// Error toast shown when permanent account deletion fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete your account. Please try again.'**
  String get deleteAccountFailed;

  /// Dialog title when Firebase requires recent login before deleting account
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity'**
  String get reauthRequiredTitle;

  /// Dialog body asking for password re-authentication before deleting account
  ///
  /// In en, this message translates to:
  /// **'For your security, enter your password to confirm deleting your account.'**
  String get reauthPasswordBody;

  /// Dialog body asking for Google re-authentication before deleting account
  ///
  /// In en, this message translates to:
  /// **'For your security, sign in again with Google to confirm deleting your account.'**
  String get reauthGoogleBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
