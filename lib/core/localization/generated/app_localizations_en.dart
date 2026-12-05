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
}
