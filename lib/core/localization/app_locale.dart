import 'package:flutter_localization/flutter_localization.dart';

/// Single source of truth for every localization key used in WanderStay.
///
/// Why this structure:
/// - Key constants (static String fields) are the compile-time contracts between
///   widgets and translation maps. Typos are caught at compile time, not runtime.
/// - Translation maps (`en`, `hi`) mirror each other 1-to-1 so a missing
///   translation is immediately visible as a gap in the map literal.
/// - `supportedLocales` is the list passed to `FlutterLocalization.init()` and
///   `MaterialApp.supportedLocales` — keeping both in sync from one place.
///
/// Adding a new key:
///   1. Declare a `static const String myKey = 'my_key';` constant here.
///   2. Add `myKey: 'English text'` to the `en` map.
///   3. Add `myKey: 'हिंदी पाठ'` to the `hi` map.
///   4. Add a typed getter to `AppStrings` in `core/extensions/app_strings.dart`.
abstract class AppLocale {
  // ── Existing global keys ──────────────────────────────────────────────────

  /// Application title shown in the OS task-switcher and browser tabs.
  static const String appTitle = 'app_title';

  /// Label for the Settings navigation entry.
  static const String settings = 'settings';

  /// Label for the language picker action inside Settings.
  static const String changeLanguage = 'change_language';

  /// Generic welcome message used on debug/placeholder screens.
  static const String helloMessage = 'hello_message';

  // ── Onboarding keys ───────────────────────────────────────────────────────
  // One key-pair (title + body) per onboarding slide, plus shared button labels.
  // These keys are stored in domain entities (OnboardingPage.titleKey /
  // OnboardingPage.bodyKey) and resolved to real strings only in the View layer
  // via `context.strings[page.titleKey]` — keeping the Cubit free of BuildContext.

  /// Headline for onboarding slide 1.
  static const String onboardingTitle1 = 'onboarding_title_1';

  /// Body description for onboarding slide 1.
  static const String onboardingBody1 = 'onboarding_body_1';

  /// Headline for onboarding slide 2.
  static const String onboardingTitle2 = 'onboarding_title_2';

  /// Body description for onboarding slide 2.
  static const String onboardingBody2 = 'onboarding_body_2';

  /// Headline for onboarding slide 3.
  static const String onboardingTitle3 = 'onboarding_title_3';

  /// Body description for onboarding slide 3.
  static const String onboardingBody3 = 'onboarding_body_3';

  /// Label for the "Skip" button that bypasses all remaining slides.
  static const String onboardingSkip = 'onboarding_skip';

  /// Label for the "Next" button that advances to the next slide.
  static const String onboardingNext = 'onboarding_next';

  /// Label for the CTA button on the final slide — begins the app journey.
  static const String onboardingGetStarted = 'onboarding_get_started';

  // ── English translation map ───────────────────────────────────────────────

  /// All English strings. Keys must match the static constants above exactly.
  static const Map<String, dynamic> en = {
    // Global
    appTitle: 'WanderStay',
    settings: 'Settings',
    changeLanguage: 'Change Language',
    helloMessage: 'Welcome back!',

    // Onboarding — Slide 1
    onboardingTitle1: 'Discover Amazing Places',
    onboardingBody1:
        'Explore thousands of handpicked hotels and stays around the world, tailored just for you.',

    // Onboarding — Slide 2
    onboardingTitle2: 'Book with Ease',
    onboardingBody2:
        'Find the perfect stay in seconds. Seamless booking, real-time availability, and instant confirmation.',

    // Onboarding — Slide 3
    onboardingTitle3: 'Travel Your Way',
    onboardingBody3:
        'From budget-friendly stays to luxury retreats — WanderStay has the right place for every journey.',

    // Onboarding — Button labels
    onboardingSkip: 'Skip',
    onboardingNext: 'Next',
    onboardingGetStarted: 'Get Started',
  };

  // ── Hindi translation map ─────────────────────────────────────────────────

  /// All Hindi (हिंदी) strings. Must have a 1-to-1 key correspondence with `en`.
  // NOTE: Same placeholder approach applies — owner replaces values when ready.
  static const Map<String, dynamic> hi = {
    // Global
    appTitle: 'वंडरस्टे',
    settings: 'सेटिंग्स',
    changeLanguage: 'भाषा बदलें',
    helloMessage: 'आपका स्वागत है!',

    // Onboarding — Slide 1
    onboardingTitle1: 'अद्भुत जगहें खोजें',
    onboardingBody1:
        'दुनिया भर के हजारों बेहतरीन होटलों और स्टे को एक्सप्लोर करें, जो सिर्फ आपके लिए चुने गए हैं।',

    // Onboarding — Slide 2
    onboardingTitle2: 'आसानी से बुक करें',
    onboardingBody2:
        'सेकंडों में परफेक्ट स्टे खोजें। आसान बुकिंग, रियल-टाइम उपलब्धता और तुरंत पुष्टि।',

    // Onboarding — Slide 3
    onboardingTitle3: 'अपने तरीके से यात्रा करें',
    onboardingBody3:
        'बजट-फ्रेंडली स्टे से लेकर लक्ज़री रिट्रीट तक — WanderStay हर यात्रा के लिए सही जगह है।',

    // Onboarding — Button labels
    onboardingSkip: 'छोड़ें',
    onboardingNext: 'आगे',
    onboardingGetStarted: 'शुरू करें',
  };

  // ── Supported locale list ─────────────────────────────────────────────────

  /// Factory helper consumed by both `FlutterLocalization.init()` and
  /// `MaterialApp.supportedLocales`. Keeping this list here — next to the maps
  /// it references — ensures a new locale is never added in one place and
  /// forgotten in the other.
  static List<MapLocale> get supportedLocales => const [
        MapLocale('en', en),
        MapLocale('hi', hi),
      ];
}