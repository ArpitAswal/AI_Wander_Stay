// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'WanderStay';

  @override
  String get exploreStays => 'Explore stays';

  @override
  String welcomeGuest(String guestName) {
    return 'Welcome, $guestName';
  }

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String onboardingPageSemantic(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get onboardingSlide1Title => 'Find stays that fit the trip';

  @override
  String get onboardingSlide1Description =>
      'Browse villas, lofts and event spaces by destination, dates and guests.';

  @override
  String get onboardingSlide2Title => 'Plan stays and events';

  @override
  String get onboardingSlide2Description =>
      'Filter by capacity and amenities for weddings, reunions and weekends away.';

  @override
  String get onboardingSlide3Title => 'Browse first, log in later';

  @override
  String get onboardingSlide3Description =>
      'Explore freely. Create an account only when you save or request a booking.';

  @override
  String get signUpTitle => 'Create account';

  @override
  String get creatingAccount => 'Creating account...';

  @override
  String get signUpSubtitle => 'Join WanderStay in a minute.';

  @override
  String get signUpHeroTagline => 'Curated stays, booked in a minute.';

  @override
  String get signUpHeroBody =>
      'Save favorite hillside tents, overwater villas, and boutique hotels with transparent pricing and 24/7 support.';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Create a strong password';

  @override
  String get passwordRuleMinLength => '6+ characters';

  @override
  String get passwordRuleLowercase => 'Lowercase';

  @override
  String get passwordRuleUppercase => 'Uppercase';

  @override
  String get passwordRuleDigit => 'Number';

  @override
  String get passwordRuleSpecial => 'Special char';

  @override
  String get nameRequiredError => 'Enter your full name.';

  @override
  String get emailRequiredError => 'Enter your email address.';

  @override
  String get emailInvalidError => 'Enter a valid email address.';

  @override
  String get passwordRequiredError => 'Enter your password.';

  @override
  String get passwordInvalidError => 'Meet all password requirements above.';

  @override
  String get signInSubtitle =>
      'Welcome back. Sign in to view saved stays and bookings.';

  @override
  String get signInSecurityNote =>
      'Your session and saved credentials are encrypted on device.';

  @override
  String get loggingIn => 'Logging in...';

  @override
  String get signInHeroTagline => 'Pick up right where you left off.';

  @override
  String get signInHeroBody =>
      'Access saved villas, upcoming reservations, and instant messaging with hosts.';

  @override
  String get signInBookingContextChip => 'Log in to continue booking';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get newHerePrompt => 'New here?';

  @override
  String get signUpAction => 'Sign up';

  @override
  String get contactSupport => 'Contact support';

  @override
  String disabledAccountSupportMessage(String email) {
    return 'This account has been disabled. Contact $email for help.';
  }

  @override
  String get legalPrefix => 'By continuing you agree to the ';

  @override
  String get termsOfService => 'Terms';

  @override
  String get legalAnd => ' and ';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get orDivider => 'or';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get logIn => 'Log in';

  @override
  String get retry => 'Retry';

  @override
  String get termsTitle => 'Terms of Service';

  @override
  String get privacyTitle => 'Privacy Policy';

  @override
  String get authBrandTagline => 'Find your next stay';

  @override
  String get authWelcomeTitle => 'Get started';

  @override
  String get authWelcomeSubtitle =>
      'Log in or sign up to save stays and request bookings.';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithEmail => 'Continue with email';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get newToWanderStay => 'New to WanderStay?';

  @override
  String get authHighlightCurated => 'Curated stays';

  @override
  String get authHighlightPricing => 'Transparent pricing';

  @override
  String get authHighlightSupport => '24/7 support';

  @override
  String socialSignInComingSoon(String provider) {
    return '$provider sign-in is coming soon.';
  }
}
