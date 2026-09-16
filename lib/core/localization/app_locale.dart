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
abstract class AppLocale {
  // ── Global Keys ────────────────────────────────────────────────────────────

  static const String appTitle = 'app_title';

  static const String settings = 'settings';

  static const String changeLanguage = 'change_language';

  static const String helloMessage = 'hello_message';

  static const String emailAddress = 'email_address';

  static const String password = 'password';

  static const String confirmPassword = 'confirm_password';

  static const String fullName = 'full_name';

  static const String homeTitle = 'home_title';

  static const String welcomeMessage = 'welcome_message';

  static const String initializationError = 'initialization_error';

  static const String criticalSubsystemError = 'critical_subsystem_error';

  static const String locationRequired = 'location_required';
  static const String locationDenied = 'location_denied';
  static const String locationExplanation = 'location_explanation';
  static const String continueLabel = 'continue_label';
  static const String cancelLabel = 'cancel_label';
  static const String gotoSettings = 'go_to_settings';
  static const String locationPermissionOff = 'location_permission_off';
  static const String enableLocationRationale = 'enable_location_rationale';
  static const String enableLabel = 'enable_label';
  static const String retry = 'retry';
  static const String userFallback = 'user_fallback';
  static const String hotelsLabel = 'hotels_label';

  // ── Onboarding Keys ────────────────────────────────────────────────────────

  static const String onboardingTitle1 = 'onboarding_title_1';

  static const String onboardingBody1 = 'onboarding_body_1';

  static const String onboardingTitle2 = 'onboarding_title_2';

  static const String onboardingBody2 = 'onboarding_body_2';

  static const String onboardingTitle3 = 'onboarding_title_3';

  static const String onboardingBody3 = 'onboarding_body_3';

  static const String onboardingSkip = 'onboarding_skip';

  static const String onboardingNext = 'onboarding_next';

  static const String onboardingGetStarted = 'onboarding_get_started';

  // ── Auth UI Keys ──────────────────────────────────────────────────────────

  static const String welcomeTitle = 'welcome_title';

  static const String helperText = 'helper_text';

  static const String rememberMe = 'remember_me';

  static const String forgotPassword = 'forgot_password';

  static const String continueWith = 'continue_with';

  static const String signIn = 'sign_in';

  static const String signUp = 'sign_up';

  static const String createAccount = 'create_account';

  static const String signUpSubtitle = 'sign_up_subtitle';

  static const String nameHint = 'name_hint';

  static const String emailHint = 'email_hint';

  static const String google = 'google';

  static const String apple = 'apple';

  static const String signInWithGoogle = 'sign_in_with_google';

  static const String dontHaveAccount = 'dont_have_account';

  static const String alreadyHaveAccount = 'already_have_account';

  static const String resetPassword = 'reset_password';

  static const String resetPasswordInstructions = 'reset_password_instructions';

  static const String sendRecoveryLink = 'send_recovery_link';

  static const String passwordResetSent = 'password_reset_sent';

  static const String verifyEmail = 'verify_email';

  static const String verificationLinkSentTo = 'verification_link_sent_to';

  static const String verifyEmailInstructions = 'verify_email_instructions';

  static const String resendEmail = 'resend_email';

  static const String verificationEmailResent = 'verification_email_resent';

  static const String cancelLogOut = 'cancel_log_out';

  static const String backToSignIn = 'back_to_sign_in';

  static const String verificationEmailSent = 'verification_email_sent';

  static const String checkVerificationStatus = 'check_verification_status';

  static const String emailNotVerified = 'email_not_verified';

  // ── Navigation & Section Keys ──────────────────────────────────────────────
  static const String home = 'home';
  static const String categories = 'categories';
  static const String map = 'map';
  static const String history = 'history';
  static const String profile = 'profile';

  // ── Home Screen Keys ───────────────────────────────────────────────────────
  static const String readyForAdventure = 'ready_for_adventure';
  static const String startExploring = 'start_exploring';
  static const String recommendedForYou = 'recommended_for_you';
  static const String noListingsAvailable = 'no_listings_available';
  static const String featuredStaysEmptyHint = 'featured_stays_empty_hint';
  static const String updatingStays = 'updating_stays';
  static const String searchAgainFor = 'search_again_for';

  // ── Stub Screen Keys ───────────────────────────────────────────────────────
  static const String comingSoon = 'coming_soon';
  static const String notAvailableMessage = 'not_available_message';

  // ── Booking.com / Home Search Keys ────────────────────────────────────────
  static const String enterCityCode = 'enter_city_code';
  static const String search = 'search';
  static const String price = 'price';
  static const String dates = 'dates';
  static const String detailsComingSoon = 'details_coming_soon';
  static const String enterCityToSearch = 'enter_city_to_search';
  static const String noStaysFound = 'no_stays_found';
  static const String bookingServiceUnavailable = 'booking_service_unavailable';
  static const String availableStays = 'available_stays';
  static const String filterStays = 'filter_stays';
  static const String reset = 'reset';
  static const String selectDatesDescription = 'select_dates_description';
  static const String travelDates = 'travel_dates';
  static const String selectDates = 'select_dates';
  static const String apply = 'apply';
  static const String taxesAndChargesIncluded = 'taxes_and_charges_included';
  static const String checkIn = 'check_in';
  static const String checkOut = 'check_out';
  static const String reviews = 'reviews';
  static const String showMore = 'show_more';
  static const String showLess = 'show_less';
  static const String noStaysAvailableTitle = 'no_stays_available_title';
  static const String noStaysAvailableSubtitle = 'no_stays_available_subtitle';
  static const String resetFilters = 'reset_filters';
  static const String noDestinationsFoundTitle = 'no_destinations_found_title';
  static const String noDestinationsFoundSubtitle =
      'no_destinations_found_subtitle';
  static const String clearSearch = 'clear_search';
  static const String searchAnotherCity = 'search_another_city';

  // ── Filter Sheet Keys ──────────────────────────────────────────────────────
  static const String numberOfAdults = 'number_of_adults';
  static const String numberOfRooms = 'number_of_rooms';
  static const String priceRange = 'price_range';
  static const String anyPrice = 'any_price';
  static const String guestsAndRooms = 'guests_and_rooms';
  static const String perNightIncTax = 'per_night_inc_tax';

  // ── Profile Screen Keys ────────────────────────────────────────────────────
  static const String darkMode = 'dark_mode';
  static const String language = 'language';
  static const String signOut = 'sign_out';

  // ── Validation Error Keys ──────────────────────────────────────────────────

  static const String emailRequired = 'email_required';

  static const String invalidEmailFormat = 'invalid_email_format';

  static const String passwordRequired = 'password_required';

  static const String passwordTooShort = 'password_too_short';

  static const String confirmPasswordRequired = 'confirm_password_required';

  static const String passwordsDoNotMatch = 'passwords_do_not_match';

  static const String nameRequired = 'name_required';

  // ── Failure & Exception Error Keys ─────────────────────────────────────────

  static const String invalidCredentialsError = 'invalid_credentials_error';

  static const String emailAlreadyInUseError = 'email_already_in_use_error';

  static const String weakPasswordError = 'weak_password_error';

  static const String userNotFoundError = 'user_not_found_error';

  static const String networkError = 'network_error';

  static const String unknownAuthError = 'unknown_auth_error';

  static const String googleSignInAbortedError = 'google_sign_in_aborted_error';

  static const String googleSignInFailedError = 'google_sign_in_failed_error';

  static const String missingGoogleTokenError = 'missing_google_token_error';

  static const String appleSignInNotSupportedError =
      'apple_sign_in_not_supported_error';

  // ── English Translation Map ───────────────────────────────────────────────

  static const Map<String, dynamic> en = {
    // Global
    appTitle: 'WanderStay',
    settings: 'Settings',
    changeLanguage: 'Change Language',
    helloMessage: 'Welcome back!',
    emailAddress: 'Email Address',
    password: 'Password',
    confirmPassword: 'Confirm Password',
    fullName: 'Full Name',
    homeTitle: 'Home',
    welcomeMessage: 'Welcome to WanderStay',
    initializationError: 'Initialization Error',
    criticalSubsystemError:
        'A critical subsystem failed to load. Please restart the app.',
    locationRequired: 'Location Required',
    locationDenied: 'Location permission denied',
    locationExplanation:
        'Location permission is required to automatically search and discover stays near you. Please enable it from the \'Settings\' section of your phone.',
    continueLabel: 'Go to settings',
    cancelLabel: 'Cancel',
    gotoSettings: 'Go to Settings',
    locationPermissionOff: 'Location permission is off',
    enableLocationRationale:
        'Enable your location permission for a better experience.',
    enableLabel: 'Enable',
    retry: 'Retry',
    userFallback: 'User',
    hotelsLabel: 'Hotels',

    // Onboarding
    onboardingTitle1: 'Discover Amazing Places',
    onboardingBody1:
        'Explore thousands of handpicked hotels and stays around the world, tailored just for you.',
    onboardingTitle2: 'Book with Ease',
    onboardingBody2:
        'Find the perfect stay in seconds. Seamless booking, real-time availability, and instant confirmation.',
    onboardingTitle3: 'Travel Your Way',
    onboardingBody3:
        'From budget-friendly stays to luxury retreats — WanderStay has the right place for every journey.',
    onboardingSkip: 'Skip',
    onboardingNext: 'Next',
    onboardingGetStarted: 'Get Started',

    // Auth UI
    welcomeTitle: 'Welcome to WanderStay',
    helperText: "Let's find your next cozy getaway.",
    rememberMe: 'Remember Me',
    forgotPassword: 'Forgot Password?',
    continueWith: 'or continue with',
    signIn: 'Sign In',
    signUp: 'Sign Up',
    createAccount: 'Create Account',
    signUpSubtitle: 'Start exploring unique stays around the world.',
    nameHint: 'John Doe',
    emailHint: 'nomad@wanderstay.com',
    google: 'Google',
    apple: 'Apple',
    signInWithGoogle: 'Sign in with Google',
    dontHaveAccount: "Don't have an account?",
    alreadyHaveAccount: 'Already have an account?',
    resetPassword: 'Reset Password',
    resetPasswordInstructions:
        'Enter your email address. If the email is registered, you will receive a link to reset your password.',
    sendRecoveryLink: 'Send Reset Link',
    passwordResetSent:
        'If the given email is registered, you will receive a link to reset your password.',
    verifyEmail: 'Verify Your Email',
    verificationLinkSentTo: 'We sent a verification link to : ',
    verifyEmailInstructions:
        "Please check your inbox to activate your account.",
    resendEmail: 'Resend Verification Link',
    verificationEmailResent: 'Verification email resent!',
    verificationEmailSent: 'Verification email sent! Please check your inbox.',
    checkVerificationStatus: 'Check Verification Status',
    emailNotVerified: 'Email is not verified yet. Please check your inbox.',
    cancelLogOut: 'Cancel / Log Out',
    backToSignIn: 'Back to Sign In',

    // Validation Errors
    emailRequired: 'Email is required',
    invalidEmailFormat: 'Enter a valid email address',
    passwordRequired: 'Password is required',
    passwordTooShort: 'Password must be at least 6 characters long',
    confirmPasswordRequired: 'Please confirm your password',
    passwordsDoNotMatch: 'Passwords do not match',
    nameRequired: 'Name is required',

    // Failure & Exception Error Keys
    invalidCredentialsError: 'Invalid email or password.',
    emailAlreadyInUseError: 'This email is already registered. Please sign in.',
    weakPasswordError: 'The password provided is too weak.',
    userNotFoundError: 'No account found for this email.',
    networkError: 'Network error. Please check your connection.',
    unknownAuthError: 'An unknown authentication error occurred.',
    googleSignInAbortedError: 'Google sign in aborted by user.',
    googleSignInFailedError: 'Failed to sign in with Google credential.',
    missingGoogleTokenError: 'Missing Google ID Token.',
    appleSignInNotSupportedError:
        'Apple Sign-In requires iOS Associated Domains configuration.',

    // Navigation
    home: 'Home',
    categories: 'Categories',
    map: 'Map',
    history: 'History',
    profile: 'Profile',

    // Home Screen
    readyForAdventure: 'Ready for your next adventure?',
    startExploring: 'Start Exploring',
    recommendedForYou: 'Recommended for you',
    noListingsAvailable: 'No listings available yet.',
    featuredStaysEmptyHint:
        'Search a city or destination to discover featured stays.',
    updatingStays: 'Updating Stays...',
    searchAgainFor: 'Search again for',

    // Stub Screens
    comingSoon: 'Coming Soon',
    notAvailableMessage: 'This section is not yet available.',

    // Booking.com / Home Search Keys
    enterCityCode: 'Enter city, country or destination (e.g. Dubai)',
    search: 'Search',
    price: 'Price',
    dates: 'Dates',
    detailsComingSoon: 'Details coming soon',
    enterCityToSearch: 'Search a city or destination to load stays.',
    noStaysFound: 'No stays found for this destination — try another search.',
    bookingServiceUnavailable:
        'Wanderstay service unavailable — try again later.',
    availableStays: 'Available Stays',
    filterStays: 'Filter Stays',
    reset: 'Reset',
    selectDatesDescription:
        'Select your arrival and departure dates to find accurate availability and pricing for your trip.',
    travelDates: 'Travel Dates',
    selectDates: 'Select dates',
    apply: 'Apply',
    taxesAndChargesIncluded: '2 Days & 1 Night, taxes & charges included',
    checkIn: 'Check-in',
    checkOut: 'Check-out',
    reviews: 'reviews',
    showMore: 'Show details',
    showLess: 'Hide details',
    noStaysAvailableTitle: 'No Stays Available',
    noStaysAvailableSubtitle:
        'We couldn\'t find any available stays for your selected dates or filters. Try adjusting your dates or exploring nearby locations.',
    resetFilters: 'Reset Filters',
    noDestinationsFoundTitle: 'No Destinations Found',
    noDestinationsFoundSubtitle:
        'We couldn\'t find any places matching your search or your location. Try searching for another city or country.',
    clearSearch: 'Clear Search',
    searchAnotherCity: 'Search Another City',

    // Filter Sheet
    numberOfAdults: 'Number of Adults',
    numberOfRooms: 'Number of Rooms',
    priceRange: 'Price Range',
    anyPrice: 'Any Price',
    guestsAndRooms: 'Guests & Rooms',
    perNightIncTax: 'per night, incl. taxes',

    // Profile Screen
    darkMode: 'Dark Mode',
    language: 'Language',
    signOut: 'Sign Out',
  };

  // ── Hindi Translation Map ─────────────────────────────────────────────────

  static const Map<String, dynamic> hi = {
    // Global
    appTitle: 'वंडरस्टे',
    settings: 'सेटिंग्स',
    changeLanguage: 'भाषा बदलें',
    helloMessage: 'आपका स्वागत है!',
    emailAddress: 'ईमेल पता',
    password: 'पासवर्ड',
    confirmPassword: 'पासवर्ड की पुष्टि करें',
    fullName: 'पूरा नाम',
    homeTitle: 'होम',
    welcomeMessage: 'वंडरस्टे में आपका स्वागत है',
    initializationError: 'प्रारंभीकरण त्रुटि',
    criticalSubsystemError:
        'एक महत्वपूर्ण उपप्रणाली लोड होने में विफल रही। कृपया ऐप पुनः प्रारंभ करें।',
    locationRequired: 'स्थान अनुमति आवश्यक',
    locationDenied: 'स्थान अनुमति अस्वीकृत',
    locationExplanation:
        'आपके आस-पास के होटलों और स्टे को खोजने के लिए स्थान अनुमति आवश्यक है। कृपया इसे अपने फ़ोन के \'सेटिंग्स\' अनुभाग से सक्षम करें।',
    continueLabel: 'सेटिंग्स पर जाएं',
    cancelLabel: 'रद्द करें',
    gotoSettings: 'सेटिंग्स पर जाएं',
    locationPermissionOff: 'स्थान अनुमति बंद है',
    enableLocationRationale:
        'बेहतर अनुभव के लिए अपने स्थान की अनुमति चालू करें।',
    enableLabel: 'सक्षम करें',
    retry: 'पुनः प्रयास करें',
    userFallback: 'उपयोगकर्ता',
    hotelsLabel: 'होटल',

    // Onboarding
    onboardingTitle1: 'अद्भुत जगहें खोजें',
    onboardingBody1:
        'दुनिया भर के हजारों बेहतरीन होटलों और स्टे को एक्सप्लोर करें, जो सिर्फ आपके लिए चुने गए हैं।',
    onboardingTitle2: 'आसानी से बुक करें',
    onboardingBody2:
        'सेकंडों में परफेक्ट स्टे खोजें। आसान बुकिंग, रियल-टाइम उपलब्धता और तुरंत पुष्टि।',
    onboardingTitle3: 'अपने तरीके से यात्रा करें',
    onboardingBody3:
        'बजट-फ्रेंडली स्टे से लेकर लक्ज़री रिट्रीट तक — WanderStay हर यात्रा के लिए सही जगह है।',
    onboardingSkip: 'छोड़ें',
    onboardingNext: 'आगे',
    onboardingGetStarted: 'शुरू करें',

    // Auth UI
    welcomeTitle: 'वंडरस्टे में आपका स्वागत है',
    helperText: 'आइए आपके अगले आरामदायक प्रवास को खोजें।',
    rememberMe: 'मुझे याद रखें',
    forgotPassword: 'पासवर्ड भूल गए?',
    continueWith: 'या इसके साथ जारी रखें',
    signIn: 'साइन इन',
    signUp: 'साइन अप',
    createAccount: 'खाता बनाएं',
    signUpSubtitle: 'दुनिया भर में अनूठे प्रवासों की खोज शुरू करें।',
    nameHint: 'जॉन डो',
    emailHint: 'nomad@wanderstay.com',
    google: 'गूगल',
    apple: 'ऐप्पल',
    signInWithGoogle: 'गूगल के साथ साइन इन करें',
    dontHaveAccount: 'क्या आपका खाता नहीं है?',
    alreadyHaveAccount: 'क्या आपके पास पहले से एक खाता मौजूद है?',
    resetPassword: 'पासवर्ड रीसेट करें',
    resetPasswordInstructions:
        'अपना ईमेल पता दर्ज करें। यदि ईमेल पंजीकृत है, तो आपको अपना पासवर्ड रीसेट करने के लिए एक लिंक प्राप्त होगा।',
    sendRecoveryLink: 'रीसेट लिंक भेजें',
    passwordResetSent:
        'यदि दिया गया ईमेल पंजीकृत है, तो आपको अपना पासवर्ड रीसेट करने के लिए एक लिंक प्राप्त होगा।',
    verifyEmail: 'अपना ईमेल सत्यापित करें',
    verificationLinkSentTo: 'हमने इस पर एक सत्यापन लिंक भेजा है : ',
    verifyEmailInstructions:
        'कृपया अपना खाता सक्रिय करने के लिए अपना इनबॉक्स देखें।',
    resendEmail: 'सत्यापन लिंक पुनः भेजें',
    verificationEmailResent: 'सत्यापन ईमेल पुनः भेज दिया गया!',
    verificationEmailSent: 'सत्यापन ईमेल भेजा गया! कृपया अपना इनबॉक्स जांचें।',
    checkVerificationStatus: 'सत्यापन स्थिति जांचें',
    emailNotVerified:
        'ईमेल अभी तक सत्यापित नहीं हुआ है। कृपया अपना इनबॉक्स देखें।',
    cancelLogOut: 'रद्द करें / लॉग आउट करें',
    backToSignIn: 'साइन इन पर वापस जाएं',

    // Validation Errors
    emailRequired: 'ईमेल आवश्यक है',
    invalidEmailFormat: 'एक मान्य ईमेल पता दर्ज करें',
    passwordRequired: 'पासवर्ड आवश्यक है',
    passwordTooShort: 'पासवर्ड कम से कम 6 अक्षरों का होना चाहिए',
    confirmPasswordRequired: 'कृपया अपने पासवर्ड की पुष्टि करें',
    passwordsDoNotMatch: 'पासवर्ड मेल नहीं खाते हैं',
    nameRequired: 'नाम आवश्यक है',

    // Failure & Exception Error Keys
    invalidCredentialsError: 'अमान्य ईमेल या पासवर्ड।',
    emailAlreadyInUseError:
        'यह ईमेल पहले से ही पंजीकृत है। कृपया साइन इन करें।',
    weakPasswordError: 'प्रदान किया गया पासवर्ड बहुत कमजोर है।',
    userNotFoundError: 'इस ईमेल के लिए कोई खाता नहीं मिला।',
    networkError: 'नेटवर्क त्रुटि। कृपया अपने कनेक्शन की जांच करें।',
    unknownAuthError: 'एक अज्ञात प्रमाणीकरण त्रुटि हुई।',
    googleSignInAbortedError:
        'उपयोगकर्ता द्वारा गूगल साइन इन रद्द कर दिया गया।',
    googleSignInFailedError: 'गूगल क्रेडेंशियल के साथ साइन इन करने में विफल।',
    missingGoogleTokenError: 'गूगल आईडी टोकन गायब है।',
    appleSignInNotSupportedError:
        'ऐप्पल साइन-इन के लिए आईओएस एसोसिएटेड डोमेन कॉन्फ़िगरेशन की आवश्यकता होती है।',

    // Navigation
    home: 'होम',
    categories: 'श्रेणियाँ',
    map: 'नक्शा',
    history: 'इतिहास',
    profile: 'प्रोफ़ाइल',

    // Home Screen
    readyForAdventure: 'अपने अगले साहसिक कार्य के लिए तैयार हैं?',
    startExploring: 'खोजना शुरू करें',
    recommendedForYou: 'आपके लिए अनुशंसित',
    noListingsAvailable: 'अभी कोई लिस्टिंग उपलब्ध नहीं है।',
    featuredStaysEmptyHint: 'विशेष स्टे देखने के लिए शहर या डेस्टिनेशन खोजें।',
    updatingStays: 'स्टे अपडेट हो रहे हैं...',
    searchAgainFor: 'फिर से खोजें:',

    // Stub Screens
    comingSoon: 'जल्द ही आ रहा है',
    notAvailableMessage: 'यह अनुभाग अभी उपलब्ध नहीं है।',

    // Booking.com / Home Search Keys
    enterCityCode: 'शहर, देश या डेस्टिनेशन दर्ज करें (जैसे Dubai)',
    search: 'खोजें',
    price: 'मूल्य',
    dates: 'तिथियां',
    detailsComingSoon: 'विवरण जल्द ही आ रहा है',
    enterCityToSearch: 'स्टे लोड करने के लिए शहर या डेस्टिनेशन खोजें।',
    noStaysFound:
        'इस डेस्टिनेशन के लिए कोई स्टे नहीं मिला — दूसरी खोज का प्रयास करें।',
    bookingServiceUnavailable:
        'Wanderstay स्टे सेवा उपलब्ध नहीं है — कृपया बाद में पुनः प्रयास करें।',
    availableStays: 'उपलब्ध स्टे',
    filterStays: 'स्टे फ़िल्टर करें',
    reset: 'रीसेट',
    selectDatesDescription:
        'अपनी यात्रा के लिए सटीक उपलब्धता और मूल्य निर्धारण खोजने के लिए अपने आगमन और प्रस्थान की तिथियों का चयन करें।',
    travelDates: 'यात्रा की तिथियां',
    selectDates: 'तिथियां चुनें',
    apply: 'लागू करें',
    taxesAndChargesIncluded: '2 दिन और 1 रात, कर और शुल्क शामिल',
    checkIn: 'चेक-इन',
    checkOut: 'चेक-आउट',
    reviews: 'समीक्षाएं',
    showMore: 'विवरण दिखाएं',
    showLess: 'विवरण छिपाएं',
    noStaysAvailableTitle: 'कोई स्टे उपलब्ध नहीं है',
    noStaysAvailableSubtitle:
        'आपकी चुनी हुई तिथियों या फ़िल्टर के लिए कोई उपलब्ध स्टे नहीं मिला। कृपया तिथियां बदलें या नज़दीकी स्थानों को एक्सप्लोर करें।',
    resetFilters: 'फ़िल्टर रीसेट करें',
    noDestinationsFoundTitle: 'कोई डेस्टिनेशन नहीं मिला',
    noDestinationsFoundSubtitle:
        'आपकी खोज या आपके स्थान से मेल खाता कोई स्थान नहीं मिला। किसी अन्य शहर या देश की खोज करें।',
    clearSearch: 'खोज साफ़ करें',
    searchAnotherCity: 'दूसरा शहर खोजें',

    // Filter Sheet
    numberOfAdults: 'वयस्कों की संख्या',
    numberOfRooms: 'कमरों की संख्या',
    priceRange: 'मूल्य सीमा',
    anyPrice: 'कोई भी मूल्य',
    guestsAndRooms: 'अतिथि और कमरे',
    perNightIncTax: 'प्रति रात, कर सहित',

    // Profile Screen
    darkMode: 'डार्क मोड',
    language: 'भाषा',
    signOut: 'साइन आउट',
  };

  // ── Supported Locale List ──────────────────────────────────────────────────

  static List<MapLocale> get supportedLocales => const [
    MapLocale('en', en),
    MapLocale('hi', hi),
  ];
}
