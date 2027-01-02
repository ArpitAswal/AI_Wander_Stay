// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'WanderStay';

  @override
  String get exploreStays => 'ठहरने के स्थान देखें';

  @override
  String welcomeGuest(String guestName) {
    return 'स्वागत है, $guestName';
  }

  @override
  String get onboardingSkip => 'छोड़ें';

  @override
  String get onboardingNext => 'आगे बढ़ें';

  @override
  String get onboardingGetStarted => 'शुरू करें';

  @override
  String onboardingPageSemantic(int current, int total) {
    return 'पृष्ठ $current / $total';
  }

  @override
  String get onboardingSlide1Title =>
      'अपनी यात्रा के अनुरूप ठहरने का स्थान खोजें';

  @override
  String get onboardingSlide1Description =>
      'गंतव्य, तिथियों और मेहमानों के अनुसार विला, लॉफ्ट और इवेंट स्पेस देखें।';

  @override
  String get onboardingSlide2Title => 'ठहरने और आयोजनों की योजना बनाएं';

  @override
  String get onboardingSlide2Description =>
      'शादियों, पारिवारिक मिलन और वीकेंड के लिए क्षमता व सुविधाओं के अनुसार फ़िल्टर करें।';

  @override
  String get onboardingSlide3Title => 'पहले देखें, बाद में लॉग इन करें';

  @override
  String get onboardingSlide3Description =>
      'स्वतंत्र रूप से ब्राउज़ करें। केवल सेव या बुकिंग अनुरोध करते समय ही खाता बनाएं।';

  @override
  String get signUpTitle => 'खाता बनाएं';

  @override
  String get creatingAccount => 'खाता बनाया जा रहा है...';

  @override
  String get signUpSubtitle => 'एक मिनट में WanderStay से जुड़ें।';

  @override
  String get signUpHeroTagline =>
      'चुनिंदा ठहरने के स्थान, मिनटों में बुक करें।';

  @override
  String get signUpHeroBody =>
      'पारदर्शी कीमत और 24/7 सहायता के साथ अपने पसंदीदा विला, हिलसाइड टेंट और बुटीक होटल सहेजें।';

  @override
  String get fullNameLabel => 'पूरा नाम';

  @override
  String get fullNameHint => 'अपना पूरा नाम दर्ज करें';

  @override
  String get emailLabel => 'ईमेल';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get passwordLabel => 'पासवर्ड';

  @override
  String get passwordHint => 'मज़बूत पासवर्ड बनाएं';

  @override
  String get passwordRuleMinLength => '6+ अक्षर';

  @override
  String get passwordRuleLowercase => 'छोटे अक्षर';

  @override
  String get passwordRuleUppercase => 'बड़े अक्षर';

  @override
  String get passwordRuleDigit => 'अंक';

  @override
  String get passwordRuleSpecial => 'विशेष चिह्न';

  @override
  String get nameRequiredError => 'अपना पूरा नाम दर्ज करें।';

  @override
  String get emailRequiredError => 'अपना ईमेल पता दर्ज करें।';

  @override
  String get emailInvalidError => 'मान्य ईमेल पता दर्ज करें।';

  @override
  String get passwordRequiredError => 'अपना पासवर्ड दर्ज करें।';

  @override
  String get passwordInvalidError => 'ऊपर दिए गए सभी पासवर्ड नियम पूरे करें।';

  @override
  String get signInSubtitle =>
      'वापसी पर स्वागत है। सहेजे गए ठहरने के स्थान और बुकिंग देखने के लिए साइन इन करें।';

  @override
  String get signInSecurityNote =>
      'आपका सत्र और सहेजे गए क्रेडेंशियल डिवाइस पर एन्क्रिप्टेड रहते हैं।';

  @override
  String get loggingIn => 'लॉग इन हो रहा है...';

  @override
  String get signInHeroTagline => 'जहां आपने छोड़ा था, वहीं से जारी रखें।';

  @override
  String get signInHeroBody =>
      'सहेजे गए विला, आगामी बुकिंग और होस्ट के साथ त्वरित चैट तक पहुंचें।';

  @override
  String get signInBookingContextChip => 'बुकिंग जारी रखने के लिए लॉग इन करें';

  @override
  String get rememberMe => 'मुझे याद रखें';

  @override
  String get forgotPassword => 'पासवर्ड भूल गए?';

  @override
  String get newHerePrompt => 'यहां नए हैं?';

  @override
  String get signUpAction => 'साइन अप करें';

  @override
  String get contactSupport => 'सहायता से संपर्क करें';

  @override
  String disabledAccountSupportMessage(String email) {
    return 'यह खाता अक्षम कर दिया गया है। सहायता के लिए $email पर संपर्क करें।';
  }

  @override
  String get legalPrefix => 'जारी रखने पर आप हमारी ';

  @override
  String get termsOfService => 'शर्तें';

  @override
  String get legalAnd => ' और ';

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String get orDivider => 'या';

  @override
  String get continueWithGoogle => 'Google से जारी रखें';

  @override
  String get alreadyHaveAccount => 'क्या आपका पहले से खाता है?';

  @override
  String get logIn => 'लॉग इन करें';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get termsTitle => 'सेवा की शर्तें';

  @override
  String get privacyTitle => 'गोपनीयता नीति';

  @override
  String get authBrandTagline => 'अपना अगला ठहरने का स्थान खोजें';

  @override
  String get authWelcomeTitle => 'शुरू करें';

  @override
  String get authWelcomeSubtitle =>
      'ठहरने के स्थान सेव करने और बुकिंग अनुरोध करने के लिए लॉग इन या साइन अप करें।';

  @override
  String get continueWithApple => 'Apple से जारी रखें';

  @override
  String get continueWithEmail => 'ईमेल से जारी रखें';

  @override
  String get continueAsGuest => 'अतिथि के रूप में जारी रखें';

  @override
  String get newToWanderStay => 'WanderStay पर नए हैं?';

  @override
  String get authHighlightCurated => 'चुनिंदा ठहरने के स्थान';

  @override
  String get authHighlightPricing => 'पारदर्शी कीमत';

  @override
  String get authHighlightSupport => '24/7 सहायता';

  @override
  String socialSignInComingSoon(String provider) {
    return '$provider साइन-इन जल्द ही उपलब्ध होगा।';
  }

  @override
  String get verifyEmailTitle => 'अपना ईमेल सत्यापित करें';

  @override
  String get verifyEmailSentPrefix => 'हमने इस पते पर एक लिंक भेजा है:';

  @override
  String get verifyEmailInstruction => 'उसे खोलें, फिर वापस आएं।';

  @override
  String get verifyEmailBookingContextChip =>
      'बुकिंग जारी रखने के लिए सत्यापित करें';

  @override
  String get verifyEmailStatusSent => 'ईमेल भेजा गया';

  @override
  String get verifyEmailNotVerified =>
      'अभी सत्यापित नहीं हुआ है। ईमेल में दिया गया लिंक खोलें।';

  @override
  String get verifyEmailTooManyRequests =>
      'बहुत अधिक अनुरोध। कृपया पुनः भेजने से पहले प्रतीक्षा करें।';

  @override
  String get verifyEmailNetworkError =>
      'कनेक्शन नहीं है। अपना नेटवर्क जांचें और पुनः प्रयास करें।';

  @override
  String get verifyEmailGenericError =>
      'अभी यह अनुरोध पूरा नहीं हो सका। कृपया पुनः प्रयास करें।';

  @override
  String get verifyEmailDiscardFailed =>
      'अभी ईमेल बदला नहीं जा सका। कृपया पुनः प्रयास करें।';

  @override
  String get verifyEmailPrimaryButton => 'मैंने सत्यापित कर दिया';

  @override
  String get verifyEmailCheckingOverlay => 'सत्यापन जांचा जा रहा है...';

  @override
  String get verifyEmailResendingOverlay => 'सत्यापन ईमेल भेजा जा रहा है...';

  @override
  String get verifyEmailDiscardingOverlay => 'खाता अपडेट किया जा रहा है...';

  @override
  String get verifyEmailResendButton => 'ईमेल पुनः भेजें';

  @override
  String verifyEmailResendCooldownButton(String time) {
    return 'ईमेल पुनः भेजें ($time)';
  }

  @override
  String get verifyEmailSpamHint => 'ईमेल नहीं मिला? स्पैम फ़ोल्डर देखें।';

  @override
  String get verifyEmailProminentHint =>
      'ईमेल नहीं मिला? अपना स्पैम फ़ोल्डर देखें, या किसी दूसरे ईमेल का उपयोग करें।';

  @override
  String get continueBrowsing => 'ब्राउज़ करना जारी रखें';

  @override
  String get useDifferentEmail => 'दूसरा ईमेल उपयोग करें';

  @override
  String get discardAccountDialogTitle => 'दूसरा ईमेल उपयोग करें?';

  @override
  String discardAccountDialogBody(String email) {
    return 'इससे $email का खाता स्थायी रूप से हट जाएगा। इसके बाद आप किसी दूसरे ईमेल से फिर से साइन अप कर सकते हैं।';
  }

  @override
  String get cancel => 'रद्द करें';

  @override
  String get removeAccountConfirm => 'हटाएं और साइन अप करें';

  @override
  String get forgotPasswordTitle => 'अपना पासवर्ड रीसेट करें';

  @override
  String get forgotPasswordSubtitle =>
      'अपना ईमेल दर्ज करें और हम आपको रीसेट लिंक भेजेंगे।';

  @override
  String get sendingResetLink => 'रीसेट लिंक भेजा जा रहा है...';

  @override
  String get sendResetLink => 'रीसेट लिंक भेजें';

  @override
  String sendResetLinkCooldownButton(String time) {
    return 'रीसेट लिंक भेजें ($time)';
  }

  @override
  String get forgotPasswordSentTitle => 'अपना ईमेल जांचें';

  @override
  String get forgotPasswordSentPrefix => 'यदि ';

  @override
  String get forgotPasswordSentSuffix =>
      ' के लिए कोई खाता मौजूद है, तो हमने पासवर्ड रीसेट करने का लिंक भेज दिया है।';

  @override
  String get tryDifferentEmail => 'कोई दूसरा ईमेल दर्ज करें';

  @override
  String get backToLogIn => 'लॉग इन पर वापस जाएं';

  @override
  String get profileTitle => 'प्रोफ़ाइल';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get signOutDialogTitle => 'WanderStay से साइन आउट करें?';

  @override
  String get signOutDialogBody => 'आप किसी भी समय फिर से लॉग इन कर सकते हैं।';

  @override
  String get signOutFailed => 'साइन आउट नहीं हो सका। पुनः प्रयास करें।';

  @override
  String get loginSuccessToast => 'सफलतापूर्वक लॉग इन हो गया।';

  @override
  String get signUpSuccessToast =>
      'खाता बन गया! कृपया अपना ईमेल सत्यापित करें।';

  @override
  String get resetPasswordSentToast => 'रीसेट लिंक भेजा गया। अपना ईमेल जांचें।';

  @override
  String get signOutSuccessToast => 'सफलतापूर्वक साइन आउट हो गया।';

  @override
  String get authErrorInvalidCredentials => 'अमान्य ईमेल या पासवर्ड।';

  @override
  String get authErrorEmailAlreadyInUse =>
      'इस ईमेल के साथ पहले से ही एक खाता मौजूद है। ईमेल या Google से लॉग इन करें।';

  @override
  String get authErrorWeakPassword => 'कृपया अधिक मज़बूत पासवर्ड चुनें।';

  @override
  String get authErrorInvalidEmail => 'मान्य ईमेल पता दर्ज करें।';

  @override
  String get authErrorUserDisabled => 'यह खाता अक्षम कर दिया गया है।';

  @override
  String get authErrorTooManyRequests =>
      'बहुत अधिक प्रयास। कृपया कुछ क्षण प्रतीक्षा करें और पुनः प्रयास करें।';

  @override
  String get authErrorOperationNotAllowed =>
      'यह साइन-इन विधि अभी उपलब्ध नहीं है।';

  @override
  String get authErrorAccountExistsWithDifferentCredential =>
      'इस ईमेल के साथ किसी अन्य साइन-इन विधि से पहले से खाता मौजूद है।';

  @override
  String get authErrorCredentialAlreadyInUse =>
      'यह Google खाता पहले से ही किसी दूसरे खाते से जुड़ा हुआ है।';

  @override
  String get authErrorCancelled => '';

  @override
  String get authErrorProviderUnavailable =>
      'इस डिवाइस पर Google साइन-इन उपलब्ध नहीं है।';

  @override
  String get authErrorRequiresRecentLogin =>
      'जारी रखने के लिए कृपया फिर से साइन इन करें।';

  @override
  String get authErrorNetwork =>
      'नेटवर्क त्रुटि। अपना कनेक्शन जांचें और पुनः प्रयास करें।';

  @override
  String get authErrorEmailSendFailed =>
      'अभी ईमेल नहीं भेजा जा सका। कृपया पुनः प्रयास करें।';

  @override
  String get authErrorUserNotFound => 'यह खाता नहीं मिल सका।';

  @override
  String get authErrorUnknown => 'प्रमाणीकरण विफल रहा। कृपया पुनः प्रयास करें।';

  @override
  String get navExplore => 'खोजें';

  @override
  String get navSaved => 'विशलिस्ट';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get legalLoadError => 'दस्तावेज़ लोड नहीं हो सका।';

  @override
  String get routeNotFoundRedirected => 'पृष्ठ नहीं मिला। खोजें पर भेजा गया।';

  @override
  String get profileGuestTitle => 'अपनी प्रोफ़ाइल देखने के लिए लॉग इन करें';

  @override
  String get profileGuestSubtitle =>
      'बुकिंग और सहेजे गए ठहरने के स्थान सभी डिवाइस पर सिंक होते हैं।';

  @override
  String get profileGuestCta => 'लॉग इन या साइन अप करें';

  @override
  String get profileEmailVerifiedChip => 'ईमेल सत्यापित';

  @override
  String get profileEmailUnverifiedChip => 'ईमेल असत्यापित';

  @override
  String get profileVerifyBannerBody =>
      'बुकिंग अनुरोध करने के लिए अपना ईमेल सत्यापित करें।';

  @override
  String get profileVerifyAction => 'सत्यापित करें';

  @override
  String get profileSectionPreferences => 'प्राथमिकताएं';

  @override
  String get profileThemeLabel => 'थीम';

  @override
  String get themeOptionAuto => 'ऑटो';

  @override
  String get themeOptionLight => 'लाइट';

  @override
  String get themeOptionDark => 'डार्क';

  @override
  String get profileLanguageLabel => 'भाषा';

  @override
  String get languageAutoTitle => 'ऑटो';

  @override
  String languageAutoSubtitle(String language) {
    return 'डिवाइस की भाषा का उपयोग करें ($language)';
  }

  @override
  String get languageSheetTitle => 'भाषा';

  @override
  String get profileSectionLegal => 'कानूनी जानकारी';

  @override
  String appVersionLabel(String version) {
    return 'WanderStay v$version';
  }

  @override
  String pendingLinkBannerMessage(String email) {
    return 'Google को $email से लिंक करने के लिए अपने पासवर्ड से लॉग इन करें।';
  }

  @override
  String get googleSignInLoading => 'Google से साइन इन हो रहा है...';

  @override
  String get googleSignInSuccessToast => 'Google से साइन इन हो गया।';

  @override
  String get googleLinkedSuccessToast => 'Google खाता लिंक हो गया!';

  @override
  String get googleLinkFailedWarningToast =>
      'साइन इन हो गया, लेकिन यह Google खाता लिंक नहीं हो सका।';

  @override
  String get profileProviderEmail => 'ईमेल';

  @override
  String get profileProviderGoogle => 'Google';

  @override
  String profileSyncPermissionDenied(String email) {
    return 'सर्वर अनुमतियों के कारण क्लाउड सिंक अवरुद्ध हो गया। सहायता के लिए $email से संपर्क करें।';
  }

  @override
  String get profileSyncOffline =>
      'आप ऑफ़लाइन प्रतीत होते हैं। सहेजा गया प्रोफ़ाइल डेटा दिखाया जा रहा है।';

  @override
  String profileSyncLocalFailed(String email) {
    return 'इस डिवाइस पर प्रोफ़ाइल सहेजा नहीं जा सका। ऐप पुनः आरंभ करें या $email से संपर्क करें।';
  }

  @override
  String profileSyncFailed(String email) {
    return 'अभी आपकी प्रोफ़ाइल सिंक नहीं हो सकी। पुनः प्रयास करें या $email से संपर्क करें।';
  }

  @override
  String exploreGreetingNamed(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get exploreGreetingGuest => 'अपना स्टे खोजें';

  @override
  String get exploreSubtitle => 'आपकी अगली यात्रा के लिए चुनिंदा आवास';

  @override
  String exploreSearchPlaceholder(String dates) {
    return 'कहाँ जाना है? · $dates';
  }

  @override
  String get exploreSelectDatesSemantic => 'चेक-इन और चेक-आउट तिथियां चुनें';

  @override
  String exploreNightsLabel(int count) {
    return '$count रातें';
  }

  @override
  String exploreLocationUsingDevice(String city) {
    return 'वर्तमान शहर: $city';
  }

  @override
  String exploreLocationFallback(String city) {
    return 'वर्तमान शहर: $city';
  }

  @override
  String get exploreLocationEnableAction => 'मेरी लोकेशन चुनें';

  @override
  String exploreLocationDisabledBanner(String city) {
    return 'लोकेशन अनुमति उपलब्ध नहीं है। $city के आवास दिखाए जा रहे हैं।';
  }

  @override
  String get exploreCategoryAll => 'सभी';

  @override
  String get exploreCategoryHotels => 'होटल';

  @override
  String get exploreCategoryVillas => 'विला';

  @override
  String get exploreCategoryApartments => 'अपार्टमेंट';

  @override
  String get exploreCategoryResorts => 'रिसॉर्ट';

  @override
  String get exploreCategoryHolidayHomes => 'हॉलिडे होम';

  @override
  String get exploreSectionDestinations => 'लोकप्रिय गंतव्य';

  @override
  String exploreSectionFeatured(String city) {
    return '$city में विशेष आवास';
  }

  @override
  String get exploreSectionTopRated => 'शीर्ष रेटेड';

  @override
  String exploreSectionCategory(String category, String city) {
    return '$city में $category';
  }

  @override
  String get exploreSeeAll => 'सभी देखें';

  @override
  String get exploreRetry => 'पुनः प्रयास करें';

  @override
  String get exploreShowingSavedCache =>
      'सहेजे गए परिणाम · लाइव दरों के लिए खींचें';

  @override
  String exploreDestinationsCount(int count) {
    return '$count आवास';
  }

  @override
  String explorePricePerNight(String price) {
    return '$price से / रात';
  }

  @override
  String exploreReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '($count समीक्षाएं)',
      one: '(1 समीक्षा)',
    );
    return '$_temp0';
  }

  @override
  String get exploreRatingNew => 'नया';

  @override
  String get exploreEmptySection =>
      'इन तिथियों या श्रेणी के लिए कोई आवास नहीं मिला।';

  @override
  String get exploreSaveToggleAdded => 'आपकी विशलिस्ट में जोड़ा गया';

  @override
  String get exploreSaveToggleRemoved => 'आपकी विशलिस्ट से हटाया गया';

  @override
  String exploreSaveSemanticAdd(String name) {
    return '$name को विशलिस्ट में जोड़ें';
  }

  @override
  String exploreSaveSemanticRemove(String name) {
    return '$name को विशलिस्ट से हटाएं';
  }

  @override
  String get exploreGuestCardTitle => 'सहेजने और सिंक करने के लिए लॉग इन करें';

  @override
  String get exploreGuestCardBody =>
      'अपने पसंदीदा आवास और यात्रा योजनाएं सभी डिवाइस पर सिंक रखें।';

  @override
  String get exploreGuestCardAction => 'लॉग इन या साइन अप करें';

  @override
  String get exploreErrorNoConnection =>
      'इंटरनेट कनेक्शन नहीं है। अपना नेटवर्क जांचें और पुनः प्रयास करें।';

  @override
  String get exploreErrorTimeout =>
      'अनुरोध में अधिक समय लगा। पुनः प्रयास करने के लिए टैप करें।';

  @override
  String get exploreErrorRateLimited =>
      'API अनुरोध सीमा पूरी हो गई है। कुछ क्षण प्रतीक्षा करें और पुनः प्रयास करें।';

  @override
  String exploreErrorRateLimitedWithRetry(int seconds) {
    return 'API अनुरोध सीमा पूरी हो गई है। $seconds सेकंड में पुनः प्रयास करें।';
  }

  @override
  String get exploreErrorMissingApiKey =>
      'इस बिल्ड के लिए RapidAPI कुंजी कॉन्फ़िगर नहीं है।';

  @override
  String get exploreErrorUnauthorized => 'आवास सेवा से प्रमाणीकरण नहीं हो सका।';

  @override
  String get exploreErrorServer => 'आवास सेवा अस्थायी रूप से अनुपलब्ध है।';

  @override
  String get exploreErrorUnknown => 'अभी यह अनुभाग लोड नहीं हो सका।';

  @override
  String get exploreSearchStubTitle => 'आवास खोजें';

  @override
  String get exploreSearchStubComingSoon =>
      'पूर्ण फ़िल्टर, मानचित्र पिन और त्वरित खोज चरण 5 में आएंगे।';

  @override
  String get listingDetailStubTitle => 'आवास विवरण';

  @override
  String get listingDetailStubComingSoon =>
      'पूर्ण गैलरी, सुविधाएं, उपलब्धता और बुकिंग प्रक्रिया चरण 6 में आएंगे।';

  @override
  String get exploreFetchingStays => 'नए आवास लोड हो रहे हैं...';

  @override
  String get exploreCheckingLocation => 'आपकी लोकेशन जांची जा रही है...';

  @override
  String get exploreLocationTurnOnPrompt =>
      'आपके डिवाइस की लोकेशन बंद है। अपने आस-पास के आवास देखने के लिए कृपया डिवाइस की लोकेशन चालू करें।';

  @override
  String get exploreLocationPermissionPrompt =>
      'लोकेशन अनुमति बंद है। अपना वर्तमान शहर उपयोग करने के लिए कृपया सेटिंग्स में लोकेशन अनुमति दें।';

  @override
  String exploreLocationPermissionDeniedNotice(String city) {
    return 'लोकेशन अनुमति नहीं मिली। $city के आवास दिखाए जा रहे हैं।';
  }

  @override
  String get exploreSearchWhereTo => 'कहाँ जाना है? · आवास खोजें';

  @override
  String exploreSectionAllStays(String city) {
    return '$city में सभी आवास';
  }

  @override
  String get exploreEmptyDestinations =>
      'अभी कोई लोकप्रिय गंतव्य उपलब्ध नहीं है।';

  @override
  String get exploreEmptyFeatured => 'अभी कोई विशेष आवास उपलब्ध नहीं है।';

  @override
  String get exploreEmptyTopRated => 'अभी कोई शीर्ष रेटेड आवास उपलब्ध नहीं है।';

  @override
  String get exploreEmptyCategoryStays =>
      'इस श्रेणी में अभी कोई आवास उपलब्ध नहीं है।';

  @override
  String get searchDestinationHint => 'कहाँ जाना है? शहर, क्षेत्र या आवास';

  @override
  String get searchClearTooltip => 'गंतव्य साफ़ करें';

  @override
  String get searchRecentTitle => 'हाल की खोजें';

  @override
  String get searchSuggestionsTitle => 'मिलते-जुलते स्थान';

  @override
  String searchAvailableCount(int count) {
    return '$count आवास उपलब्ध';
  }

  @override
  String get searchFilterTooltip => 'फ़िल्टर';

  @override
  String get searchSortDefault => 'अनुशंसित';

  @override
  String get searchFilterSheetTitle => 'आवास फ़िल्टर करें';

  @override
  String get searchFilterRoomsLabel => 'कमरे';

  @override
  String searchFilterRoomsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कमरे',
      one: '1 कमरा',
    );
    return '$_temp0';
  }

  @override
  String get searchFilterAdultsLabel => 'वयस्क';

  @override
  String searchFilterAdultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वयस्क',
      one: '1 वयस्क',
    );
    return '$_temp0';
  }

  @override
  String get searchFilterDatesLabel => 'तारीखें';

  @override
  String get searchFilterPriceLabel => 'बजट सीमा';

  @override
  String get searchFilterRatingLabel => 'अतिथि समीक्षा स्कोर';

  @override
  String get searchFilterPopularLabel => 'लोकप्रिय फ़िल्टर';

  @override
  String get searchFilterReset => 'रीसेट करें';

  @override
  String get searchFilterApply => 'फ़िल्टर लागू करें';

  @override
  String get searchEndOfResults => 'आप परिणामों के अंत तक पहुँच गए हैं';

  @override
  String get searchEmptyFiltered =>
      'आपके चुने गए फ़िल्टर से कोई आवास मेल नहीं खाता। कृपया कीमत, श्रेणी या तारीखें बदलें।';

  @override
  String get searchEmptyDefault =>
      'इस गंतव्य और तारीखों के लिए कोई आवास नहीं मिला।';

  @override
  String get searchResetFiltersAction => 'फ़िल्टर रीसेट करें';

  @override
  String get searchShowOnMap => 'मानचित्र पर दिखाएं';

  @override
  String searchEmptyCategory(String category, String city) {
    return '$city में कोई $category नहीं मिला';
  }

  @override
  String get searchShowAllCategories => 'सभी श्रेणियां दिखाएं';

  @override
  String searchEmptyRatingAndPrice(String rating, String price) {
    return '$price से कम में $rating वाले कोई आवास नहीं';
  }

  @override
  String searchEmptyRatingOnly(String rating) {
    return '$rating वाले कोई आवास नहीं';
  }

  @override
  String searchEmptyPriceOnly(String price) {
    return '$price से कम में कोई आवास नहीं';
  }

  @override
  String get searchClearRatingAndPrice => 'रेटिंग और कीमत साफ़ करें';

  @override
  String searchEmptyDestination(String city) {
    return '$city में अभी कोई आवास नहीं है';
  }

  @override
  String get searchChooseAnotherDestination => 'दूसरा गंतव्य चुनें';

  @override
  String exploreSectionStaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्टे',
      one: '1 स्टे',
    );
    return '$_temp0';
  }

  @override
  String exploreDestinationsSummaryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count गंतव्य',
      one: '1 गंतव्य',
    );
    return '$_temp0';
  }

  @override
  String get exploreErrorTitleOffline => 'आप ऑफ़लाइन हैं';

  @override
  String get exploreErrorBodyOffline =>
      'अपना इंटरनेट कनेक्शन जांचें और पुनः प्रयास करें।';

  @override
  String get exploreErrorTitleTimeout => 'अनुरोध का समय समाप्त';

  @override
  String get exploreErrorBodyTimeout =>
      'अपेक्षा से अधिक समय लगा। कृपया पुनः प्रयास करें।';

  @override
  String get exploreErrorTitleRateLimited => 'बहुत अधिक अनुरोध';

  @override
  String get exploreErrorBodyRateLimited =>
      'कृपया पुनः खोजने से पहले कुछ क्षण प्रतीक्षा करें।';

  @override
  String exploreErrorBodyRateLimitedWithRetry(int seconds) {
    return 'कृपया पुनः प्रयास करने से पहले $seconds सेकंड प्रतीक्षा करें।';
  }

  @override
  String get exploreErrorTitleGeneric => 'कुछ गलत हो गया';

  @override
  String get exploreErrorBodyGeneric =>
      'अभी आवास लोड नहीं हो सके। कृपया पुनः प्रयास करें।';

  @override
  String get searchToolbarLoading => 'आवास खोजे जा रहे हैं...';

  @override
  String get searchToolbarUnavailable => 'परिणाम उपलब्ध नहीं हैं';

  @override
  String get detailNotAvailableTitle => 'आवास विवरण उपलब्ध नहीं है';

  @override
  String get detailNotAvailableBody =>
      'इस आवास का विवरण अभी उपलब्ध नहीं है। कृपया कोई अन्य प्रॉपर्टी देखें या बाद में पुनः प्रयास करें।';

  @override
  String get detailGoBack => 'वापस जाएं';

  @override
  String get detailAmenitiesHighlightsTitle => 'सुविधाएं और विशेषताएं';

  @override
  String detailShowAllAmenities(int count) {
    return 'सभी देखें ($count)';
  }

  @override
  String get detailShowLessAmenities => 'कम दिखाएं';

  @override
  String get detailRoomOptionsTitle => 'कमरे और ठहराव विवरण';

  @override
  String get detailPoliciesTitle => 'नीतियां और महत्वपूर्ण जानकारी';

  @override
  String get detailFreeCancellation => 'मुफ़्त रद्दीकरण';

  @override
  String get detailNonRefundable => 'गैर-वापसी योग्य';

  @override
  String detailRoomsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कमरे उपलब्ध',
      one: 'केवल 1 कमरा शेष',
    );
    return '$_temp0';
  }

  @override
  String get detailSoldOut => 'फिलहाल उपलब्ध नहीं';

  @override
  String detailMaxGuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अतिथि',
      one: '1 अतिथि',
    );
    return 'अधिकतम $_temp0';
  }

  @override
  String detailRoomSize(int size) {
    return '$size वर्ग मी.';
  }

  @override
  String detailDistanceFromCenter(String distance) {
    return 'शहर के केंद्र से $distance किमी';
  }

  @override
  String get detailBookStay => 'स्टे जोड़ें';

  @override
  String detailTaxesAndCharges(String price) {
    return '+$price कर और शुल्क';
  }

  @override
  String get detailActionWishlist => 'विशलिस्ट';

  @override
  String get detailActionSaved => 'विशलिस्ट में';

  @override
  String get detailActionCheckout => 'चेकआउट';

  @override
  String get detailActionShare => 'शेयर';

  @override
  String get detailShareCopied => 'शेयर करने के लिए स्टे विवरण कॉपी हो गया।';

  @override
  String detailShareMessage(String name, String location, String url) {
    return 'WanderStay पर $name ($location) देखें:\n$url';
  }

  @override
  String get detailShareFailed => 'अभी शेयर शीट नहीं खोली जा सकी।';

  @override
  String get detailRoomQuantity => 'कमरे की संख्या';

  @override
  String detailRoomCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कमरे',
      one: '1 कमरा',
    );
    return '$_temp0';
  }

  @override
  String detailGuestReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अतिथि समीक्षाएं',
      one: '1 अतिथि समीक्षा',
    );
    return '$_temp0';
  }

  @override
  String detailTotalForStayWithRooms(String price, int rooms, int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      rooms,
      locale: localeName,
      other: '$rooms कमरे',
      one: '1 कमरा',
    );
    String _temp1 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights रातें',
      one: '1 रात',
    );
    return 'कुल $price से ($_temp0 · $_temp1)';
  }

  @override
  String get detailBookingComingSoon => 'बुकिंग सारांश अगले चरण में आएगा।';

  @override
  String get detailMapComingSoon => 'इंटरैक्टिव मानचित्र आगामी चरण में आएगा।';

  @override
  String get detailGeniusDeal => 'जीनियस डील';

  @override
  String detailPhotoCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get exploreSectionDetailPreview => 'विवरण सहित आवास';

  @override
  String get exploreEmptyDetailPreview =>
      'कैश्ड विवरण वाला कोई आवास उपलब्ध नहीं है।';

  @override
  String get detailAllRoomsBooked => 'सभी कमरे बुक हैं';

  @override
  String get detailLastRoomAvailable => 'केवल 1 कमरा शेष!';

  @override
  String detailFewRoomsLeft(int count) {
    return 'जल्दी करें, $count कमरे शेष';
  }

  @override
  String detailMaxRoomsAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कमरे',
      one: '1 कमरा',
    );
    return 'अधिकतम $_temp0 उपलब्ध';
  }

  @override
  String get savedTitle => 'विशलिस्ट';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आवास',
      one: '1 आवास',
    );
    return '$_temp0';
  }

  @override
  String get savedGuestBannerMessage =>
      'इस डिवाइस पर सहेजा गया। अपनी विशलिस्ट सिंक करने के लिए लॉग इन करें।';

  @override
  String get savedGuestBannerAction => 'लॉग इन';

  @override
  String get savedOfflineBanner =>
      'ऑफ़लाइन — ऑनलाइन होते ही बदलाव सिंक हो जाएंगे।';

  @override
  String get savedSyncErrorPermission =>
      'खाता अनुमति के कारण आपकी विशलिस्ट सिंक नहीं हो सकी।';

  @override
  String get savedSyncErrorOffline =>
      'ऑफ़लाइन — विशलिस्ट के बदलाव बाद में सिंक होंगे।';

  @override
  String get savedSyncErrorGeneric => 'अभी आपकी विशलिस्ट सिंक नहीं हो सकी।';

  @override
  String get savedEmptyTitle => 'आपकी विशलिस्ट खाली है';

  @override
  String get savedEmptySubtitle =>
      'अपनी पसंदीदा जगहों को सहेजने के लिए किसी भी आवास पर हार्ट दबाएं।';

  @override
  String get savedEmptyCta => 'आवास देखें';

  @override
  String savedLastSeenPrice(String price) {
    return 'पिछली बार देखा गया $price / रात';
  }

  @override
  String get savedRemoveDialogTitle => 'विशलिस्ट से हटाएं?';

  @override
  String savedRemoveDialogMessage(String name) {
    return 'क्या आप $name को अपनी विशलिस्ट से हटाना चाहते हैं?';
  }

  @override
  String get savedRemoveDialogConfirm => 'हटाएं';

  @override
  String get savedActionView => 'देखें';

  @override
  String get savedActionUndo => 'पूर्ववत करें';

  @override
  String savedRemovedWithUndo(String name) {
    return '$name हटाया गया';
  }

  @override
  String get wishlistClearAllTooltip => 'विशलिस्ट साफ़ करें';

  @override
  String get wishlistClearDialogTitle => 'विशलिस्ट साफ़ करें?';

  @override
  String get wishlistClearDialogMessage =>
      'क्या आप अपनी विशलिस्ट से सभी आवास हटाना चाहते हैं? इसे पूर्ववत नहीं किया जा सकता।';

  @override
  String get wishlistClearDialogConfirm => 'सभी हटाएं';

  @override
  String get wishlistClearedToast => 'विशलिस्ट साफ़ कर दी गई';

  @override
  String get cartTitle => 'कार्ट';

  @override
  String cartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आवास',
      one: '1 आवास',
    );
    return '$_temp0';
  }

  @override
  String get cartIconSemantic => 'कार्ट खोलें';

  @override
  String get cartGuestTitle => 'अपना कार्ट देखने के लिए साइन इन करें';

  @override
  String get cartGuestSubtitle =>
      'अपने सभी डिवाइस पर बुक करने के लिए तैयार आवास सहेज कर रखें।';

  @override
  String get cartGuestSignInCta => 'साइन इन करें';

  @override
  String get cartSheetTitle => 'कार्ट का उपयोग करने के लिए साइन इन करें';

  @override
  String get cartSheetSubtitle =>
      'कार्ट में आवास जोड़ने और चेकआउट करने के लिए साइन इन करें।';

  @override
  String get cartEmptyTitle => 'आपका कार्ट खाली है';

  @override
  String get cartEmptySubtitle =>
      'यात्रा की योजना बनाने के लिए एक्सप्लोर या खोज से आवास जोड़ें।';

  @override
  String get cartEmptyCta => 'आवास देखें';

  @override
  String get cartOfflineBanner =>
      'ऑफ़लाइन — ऑनलाइन होते ही कार्ट बदलाव सिंक हो जाएंगे।';

  @override
  String get cartSyncErrorPermission =>
      'खाता अनुमति के कारण आपका कार्ट सिंक नहीं हो सका।';

  @override
  String get cartSyncErrorOffline =>
      'ऑफ़लाइन — कार्ट बदलाव बाद में सिंक होंगे।';

  @override
  String get cartSyncErrorGeneric => 'अभी आपका कार्ट सिंक नहीं हो सका।';

  @override
  String get cartRemoveDialogTitle => 'कार्ट से हटाएं?';

  @override
  String cartRemoveDialogMessage(String name) {
    return 'क्या आप $name को अपने कार्ट से हटाना चाहते हैं?';
  }

  @override
  String get cartRemoveTooltip => 'कार्ट से हटाएं';

  @override
  String get cartClearAllTooltip => 'कार्ट साफ़ करें';

  @override
  String get cartClearDialogTitle => 'कार्ट साफ़ करें?';

  @override
  String get cartClearDialogMessage =>
      'क्या आप अपने कार्ट से सभी आवास हटाना चाहते हैं? इसे पूर्ववत नहीं किया जा सकता।';

  @override
  String get cartClearedToast => 'कार्ट साफ़ कर दिया गया';

  @override
  String get cartItemRemovedToast => 'कार्ट से हटाया गया';

  @override
  String get cartProceedToCheckout => 'चेकआउट';

  @override
  String cartCheckoutComingSoon(String name) {
    return '$name के लिए चेकआउट अगले चरण में आएगा।';
  }

  @override
  String get cartProfileSubtitleEmpty => 'बुक करने के लिए तैयार आवास देखें';

  @override
  String cartProfileSubtitleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'कार्ट में $count आवास',
      one: 'कार्ट में 1 आवास',
    );
    return '$_temp0';
  }

  @override
  String cartGuestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अतिथि',
      one: '1 अतिथि',
    );
    return '$_temp0';
  }

  @override
  String get detailAddedToCartToast => 'आपके कार्ट में जोड़ा गया';

  @override
  String get detailViewInCart => 'कार्ट देखें';

  @override
  String get detailAlreadyInCartToast => 'यह आवास पहले से आपके कार्ट में है';

  @override
  String get detailUpdatedCartToast => 'आपके कार्ट में अपडेट किया गया';

  @override
  String get cartPolicyMore => 'नीतियां';

  @override
  String get cartPoliciesSheetTitle => 'रद्दीकरण और नीतियां';

  @override
  String cartNightlyRate(String price) {
    return '$price / रात';
  }

  @override
  String cartDateRangeSameMonth(
      int startDay, int endDay, String month, int year) {
    return '$startDay से $endDay $month, $year';
  }

  @override
  String cartDateRangeCrossMonth(int startDay, String startMonth, int startYear,
      int endDay, String endMonth, int endYear) {
    return '$startDay $startMonth $startYear से $endDay $endMonth $endYear';
  }

  @override
  String cartGrandTotalSummary(int stays, int rooms) {
    String _temp0 = intl.Intl.pluralLogic(
      stays,
      locale: localeName,
      other: '$stays आवास',
      one: '1 आवास',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rooms,
      locale: localeName,
      other: '$rooms कमरे',
      one: '1 कमरा',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String cartTotalBookingPrice(String price) {
    return 'कुल बुकिंग मूल्य : $price';
  }

  @override
  String cartTaxesIncluded(String price) {
    return '$price कर और शुल्क शामिल';
  }

  @override
  String get cartRoomsLabel => 'कमरे की संख्या';

  @override
  String cartDateWithNights(String dateRange, int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights रातें',
      one: '1 रात',
    );
    return '$dateRange · $_temp0';
  }

  @override
  String cartStayTotalNights(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights रातें',
      one: '1 रात',
    );
    return 'आवास कुल · $_temp0';
  }

  @override
  String cartInclTaxes(String price) {
    return '$price कर और शुल्क शामिल';
  }

  @override
  String cartTotalPrices(String price) {
    return 'कुल कीमत : $price';
  }

  @override
  String cartStaysWithTaxesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आवास',
      one: '1 आवास',
    );
    return '$_temp0 · कर और शुल्क शामिल';
  }

  @override
  String get phoneRequiredError => 'अपना फ़ोन नंबर दर्ज करें।';

  @override
  String get phoneInvalidError => 'मान्य फ़ोन नंबर दर्ज करें (7–15 अंक)।';

  @override
  String get checkoutTitle => 'चेकआउट';

  @override
  String checkoutStaysSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आपके आवास ($count)',
      one: 'आपका आवास',
    );
    return '$_temp0';
  }

  @override
  String get checkoutGuestSectionTitle => 'अतिथि विवरण';

  @override
  String get checkoutGuestSectionSubtitle =>
      'आपके खाते से पहले से भरा गया है। संपत्ति से संपर्क के लिए फ़ोन नंबर आवश्यक है।';

  @override
  String get checkoutPhoneLabel => 'फ़ोन नंबर';

  @override
  String get checkoutPhoneHint => '+91 98765 43210';

  @override
  String get checkoutPriceSummaryTitle => 'मूल्य विवरण';

  @override
  String get checkoutRoomsLabel => 'कमरे';

  @override
  String get checkoutNightsLabel => 'रातें';

  @override
  String checkoutNightsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रातें',
      one: '1 रात',
    );
    return '$_temp0';
  }

  @override
  String get checkoutSubtotalLabel => 'कमरे का उप-कुल';

  @override
  String get checkoutTaxesLabel => 'कर और शुल्क';

  @override
  String get checkoutTotalPayableLabel => 'कुल देय राशि';

  @override
  String get checkoutRecheckButton => 'दर रीफ्रेश करें';

  @override
  String get checkoutRecheckingBanner =>
      'नवीनतम आवास कीमतें सत्यापित हो रही हैं...';

  @override
  String get checkoutPriceVerifiedBadge => 'दरें सत्यापित';

  @override
  String checkoutPriceUpdatedBanner(String price) {
    return 'नवीनतम दर अपडेट की गई ($price)।';
  }

  @override
  String get checkoutPriceRecheckOfflineNote =>
      'सहेजी गई कीमत दिखाई जा रही है (लाइव दर जांच अभी उपलब्ध नहीं है)।';

  @override
  String get checkoutProceedToPayment => 'बुक और भुगतान करें';

  @override
  String get checkoutPaymentTitle => 'भुगतान';

  @override
  String get checkoutPaymentStubHeadline => 'भुगतान के लिए तैयार';

  @override
  String get checkoutPaymentStubSubtitle =>
      'भुगतान प्रक्रिया और बुकिंग पुष्टि अगले चरण में आएगी।';

  @override
  String checkoutPaymentGuestSummary(String name, String phone) {
    return 'संपर्क: $name · $phone';
  }

  @override
  String get checkoutPaymentBackButton => 'चेकआउट पर वापस जाएं';

  @override
  String get paymentCreatingOrderOverlay => 'भुगतान प्रोसेस हो रहा है...';

  @override
  String get paymentProcessingOverlay => 'Razorpay खुल रहा है...';

  @override
  String get paymentVerifyingOverlay => 'भुगतान सत्यापित हो रहा है...';

  @override
  String get paymentConfirmingOverlay => 'बुकिंग की पुष्टि हो रही है...';

  @override
  String get paymentReviewTitle => 'भुगतान के लिए तैयार';

  @override
  String get paymentReviewSubtitle =>
      'अपने आवास की कुल राशि जांचें और Razorpay से भुगतान विधि चुनें।';

  @override
  String get paymentTotalLabel => 'कुल राशि';

  @override
  String paymentTaxesIncludedLine(String taxes) {
    return '$taxes कर और शुल्क शामिल';
  }

  @override
  String paymentPaidWithMethod(String taxes, String method) {
    return '$taxes कर और शुल्क शामिल\n$method से भुगतान';
  }

  @override
  String get paymentColumnDates => 'तारीखें';

  @override
  String get paymentColumnStay => 'आवास';

  @override
  String get paymentColumnGuests => 'अतिथि';

  @override
  String paymentMultiStayCount(int count) {
    return '$count आवास';
  }

  @override
  String get paymentReadyToPayButton => 'पुष्टि करें और भुगतान करें';

  @override
  String get paymentGuestNameLabel => 'अतिथि का नाम';

  @override
  String get paymentGuestPhoneLabel => 'फ़ोन नंबर';

  @override
  String get paymentStaysCountLabel => 'आवास की संख्या';

  @override
  String paymentStayCountValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आवास',
      one: '1 आवास',
    );
    return '$_temp0';
  }

  @override
  String get paymentNoMethodsAvailableError =>
      'यह भुगतान विधि चयनित मुद्रा के लिए उपलब्ध नहीं है। कृपया कोई अन्य विकल्प चुनें।';

  @override
  String paymentBillTotalHeader(String amount) {
    return 'कुल बिल: $amount';
  }

  @override
  String get paymentSheetCategoryUpi => 'UPI भुगतान';

  @override
  String get paymentMethodUpiPayTitle => 'UPI से भुगतान करें';

  @override
  String get paymentMethodUpiPaySubtitle =>
      'किसी भी UPI ऐप या UPI ID से भुगतान करें';

  @override
  String get paymentUpiInstalledLabel =>
      'अपने इंस्टॉल किए गए UPI ऐप्स से भुगतान करें';

  @override
  String paymentUpiLimitExceededNote(String amount) {
    return '$amount के लिए UPI उपलब्ध नहीं है। कृपया कार्ड या नेटबैंकिंग चुनें।';
  }

  @override
  String get paymentSheetCategoryCards => 'कार्ड';

  @override
  String get paymentSheetCategoryWallets => 'वॉलेट';

  @override
  String get paymentSheetCategoryPayOnDelivery => 'डिलीवरी पर भुगतान';

  @override
  String get paymentMethodPayOnDeliveryTitle => 'डिलीवरी पर भुगतान';

  @override
  String get paymentMethodPayOnDeliveryUnavailableNote =>
      '\$500 से अधिक की बुकिंग के लिए नकद भुगतान उपलब्ध नहीं है।';

  @override
  String get paymentSheetCategoryNetbanking => 'नेटबैंकिंग';

  @override
  String get paymentMethodCardTitle => 'क्रेडिट या डेबिट कार्ड';

  @override
  String get paymentMethodCardSubtitle => 'Visa, Mastercard और RuPay';

  @override
  String get paymentMethodWalletsTitle => 'डिजिटल वॉलेट';

  @override
  String get paymentMethodWalletsSubtitle => 'Amazon Pay, Mobikwik और अन्य';

  @override
  String get paymentMethodNetbankingTitle => 'नेटबैंकिंग';

  @override
  String get paymentMethodNetbankingSubtitle => 'सभी प्रमुख भारतीय बैंक उपलब्ध';

  @override
  String get paymentSheetActionPay => 'भुगतान';

  @override
  String get paymentCancelledMessage =>
      'भुगतान रद्द कर दिया गया। कोई बुकिंग नहीं बनी और आपका आवास कार्ट में सुरक्षित है।';

  @override
  String get paymentFailedMessage =>
      'भुगतान पूरा नहीं हो सका। कोई बुकिंग नहीं बनी और आपका आवास कार्ट में सुरक्षित है।';

  @override
  String get paymentMissingKeyError =>
      'Razorpay Key ID उपलब्ध नहीं है। कृपया अपनी स्थानीय .env फ़ाइल में RAZORPAY_KEY_ID जोड़ें और --dart-define-from-file=.env के साथ बिल्ड करें।';

  @override
  String get paymentMissingBackendUrlError =>
      'भुगतान सत्यापन सर्वर URL सेट नहीं है। कृपया payment_backend को Vercel या Render पर डिप्लॉय करें और .env में PAYMENT_API_BASE_URL जोड़ें।';

  @override
  String get paymentMissingProfileError =>
      'आपकी बुकिंग प्रोफ़ाइल उपलब्ध नहीं है। कृपया आगे बढ़ने के लिए इसे अपडेट करें।';

  @override
  String get bookingConfirmedTitle => 'बुकिंग पक्की हो गई!';

  @override
  String get bookingConfirmedSubtitle =>
      'आपका आरक्षण पक्का हो गया है। WanderStay के साथ शुभ यात्रा!';

  @override
  String get bookingPendingSyncTitle =>
      'भुगतान प्राप्त — पुष्टि सिंक हो रही है';

  @override
  String get bookingPendingSyncSubtitle =>
      'आपका भुगतान प्राप्त हो गया है और बुकिंग ऑफ़लाइन सहेज ली गई है। कनेक्शन मिलने पर यह अपने आप सिंक हो जाएगी—आपसे दोबारा शुल्क नहीं लिया जाएगा।';

  @override
  String bookingAttemptIdLabel(String attemptId) {
    return 'बुकिंग आईडी: $attemptId';
  }

  @override
  String bookingConfirmedToast(String bookingId) {
    return 'आपकी WanderStay बुकिंग पक्की हो गई है।\nबुकिंग आईडी: $bookingId';
  }

  @override
  String get bookingIdCopiedToast => 'बुकिंग आईडी कॉपी हो गई';

  @override
  String get bookingExploreAction => 'आवास खोजें';

  @override
  String get bookingViewTripsAction => 'मेरी यात्राएं देखें';

  @override
  String get tripsTitle => 'मेरी यात्राएं';

  @override
  String tripsProfileCountSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count यात्राएं',
      one: '1 यात्रा',
      zero: 'अभी कोई यात्रा नहीं',
    );
    return '$_temp0';
  }

  @override
  String get tripsProfileGuestSubtitle => 'अपनी बुक की गई यात्राएं देखें';

  @override
  String get tripsGuestTitle => 'अपनी यात्राएं देखने के लिए साइन इन करें';

  @override
  String get tripsGuestSubtitle =>
      'साइन इन करने के बाद आपकी पक्की बुकिंग और चेक-इन विवरण यहां दिखेंगे।';

  @override
  String get tripsEmptyTitle => 'अभी कोई यात्रा नहीं';

  @override
  String get tripsEmptySubtitle =>
      'एक्सप्लोर या कार्ट से आवास बुक करें और आपकी सभी बुकिंग यहां दिखेंगी।';

  @override
  String get tripsStatusConfirmed => 'पुष्ट';

  @override
  String get tripsStatusPendingSync => 'पुष्टि सिंक हो रही है';

  @override
  String get checkoutUnavailableTitle => 'चेकआउट विवरण उपलब्ध नहीं है';

  @override
  String get checkoutUnavailableSubtitle =>
      'हम अभी चेकआउट के लिए यह आवास लोड नहीं कर सके।';

  @override
  String get checkinDetailsTitle => 'बुकिंग प्रोफ़ाइल';

  @override
  String get checkinDetailsProfileSubtitle =>
      'बुकिंग चेक-इन विवरण प्रबंधित करें';

  @override
  String get checkinEmptyHeadline => 'अतिथि सत्यापन';

  @override
  String get checkinEmptySubtitle =>
      'चेक-इन सत्यापन के लिए अपना बुकिंग विवरण सहेजें।';

  @override
  String get checkinAddButton => 'नई बुकिंग प्रोफ़ाइल';

  @override
  String get checkinAlternateButton => 'बदलें';

  @override
  String checkinProfileNumber(int index) {
    return 'अतिथि प्रोफ़ाइल $index';
  }

  @override
  String checkinProfilesLimitNote(int count) {
    return '2 में से $count चेक-इन प्रोफ़ाइल सहेजी गई हैं। दूसरी जोड़ने के लिए मौजूदा प्रोफ़ाइल हटाएं।';
  }

  @override
  String get checkinEmptyProfilesTitle => 'कोई चेक-इन विवरण सहेजा नहीं गया';

  @override
  String get checkinEmptyProfilesSubtitle =>
      'अपने आवास पर तेज़ चेक-इन के लिए अधिकतम 2 अतिथि और सरकारी आईडी प्रोफ़ाइल सहेजें।';

  @override
  String get checkinFormAddTitle => 'बुकिंग प्रोफ़ाइल जोड़ें';

  @override
  String get checkinFormEditTitle => 'बुकिंग प्रोफ़ाइल संपादित करें';

  @override
  String get checkinPhoneHint => '9876543210';

  @override
  String get phoneInvalid10DigitsError =>
      'मान्य 10 अंकों का मोबाइल नंबर दर्ज करें।';

  @override
  String get checkinGovtIdLabel => 'आधिकारिक सरकारी आईडी नंबर';

  @override
  String get checkinGovtIdHint => 'आधार, पैन या ड्राइविंग लाइसेंस दर्ज करें';

  @override
  String get checkinPinLabel => 'सत्यापन पिन';

  @override
  String get checkinPinHelper =>
      'सुरक्षा और प्रमाणीकरण के लिए 4 अंकों का सत्यापन पिन दर्ज करें।';

  @override
  String get checkinPinSetBadge => 'पिन सेट है';

  @override
  String get checkinResidentIndiaBadge => 'निवासी (भारत)';

  @override
  String get checkinForeignVisitorBadge => 'विदेशी आगंतुक';

  @override
  String get checkinForeignVisitorCheckbox =>
      'पर्यटक / आगंतुक / प्रवासी / छात्र';

  @override
  String get checkinForeignVisitorDisclaimer =>
      'चेक-इन पर पासपोर्ट सत्यापन अनिवार्य है। सत्यापन न होने पर 30% शुल्क के साथ बुकिंग रद्द कर दी जाएगी।';

  @override
  String get checkinSaveButton => 'विवरण सहेजें';

  @override
  String get checkinSavingOverlay => 'बुकिंग प्रोफ़ाइल सहेजी जा रही है...';

  @override
  String get checkinSavedToast => 'चेक-इन विवरण सहेजे गए';

  @override
  String get checkinDeleteDialogTitle => 'चेक-इन विवरण हटाएं?';

  @override
  String checkinDeleteDialogMessage(String name) {
    return 'क्या आप $name का चेक-इन और आईडी सत्यापन विवरण हटाना चाहते हैं?';
  }

  @override
  String get checkinDeletedToast => 'चेक-इन विवरण हटाया गया';

  @override
  String get govtIdRequiredError => 'अपना आधिकारिक सरकारी आईडी नंबर दर्ज करें।';

  @override
  String get govtIdInvalidError =>
      'मान्य सरकारी आईडी दर्ज करें (6–20 अक्षर या अंक)।';

  @override
  String get checkinPinRequiredError => '4 अंकों का सत्यापन पिन दर्ज करें।';

  @override
  String get checkinPinInvalidError => 'सत्यापन पिन 4 अंकों का होना चाहिए।';

  @override
  String get checkinSaveFailedError =>
      'अभी चेक-इन विवरण सहेजे नहीं जा सके। कृपया पुनः प्रयास करें।';

  @override
  String get checkinEditBlockedNote =>
      'चेक-इन विवरण केवल आपकी प्रोफ़ाइल से संपादित या हटाए जा सकते हैं।';

  @override
  String get checkinAddBeforePaymentHint =>
      'आगे बढ़ने के लिए ऊपर चेक-इन विवरण जोड़ें';

  @override
  String get biometricSignInToggleTitle => 'बायोमेट्रिक साइन-इन';

  @override
  String get biometricSignInToggleSubtitle =>
      'फ़िंगरप्रिंट या Face ID से तुरंत साइन-इन करें';

  @override
  String get biometricPromptTitle => 'WanderStay में साइन-इन करें';

  @override
  String get biometricPromptEnableSubtitle =>
      'बायोमेट्रिक साइन-इन चालू करने के लिए अपनी पहचान सत्यापित करें';

  @override
  String biometricPromptSignInSubtitle(String account) {
    return '$account के रूप में साइन-इन करने के लिए पहचान सत्यापित करें';
  }

  @override
  String get biometricQuickSignInCta => 'फ़िंगरप्रिंट उपयोग करें';

  @override
  String get biometricEnabledToast => 'बायोमेट्रिक साइन-इन चालू हो गया';

  @override
  String get biometricDisabledToast => 'बायोमेट्रिक साइन-इन बंद हो गया';

  @override
  String get biometricNotEnrolledError =>
      'इस डिवाइस पर कोई फ़िंगरप्रिंट या Face ID सेट नहीं है।';

  @override
  String get biometricUnavailableError =>
      'इस डिवाइस पर बायोमेट्रिक प्रमाणीकरण उपलब्ध नहीं है।';

  @override
  String get biometricLockedOutError =>
      'कई असफल प्रयासों के कारण बायोमेट्रिक्स अस्थायी रूप से लॉक हैं।';

  @override
  String get biometricCancelledNotice =>
      'बायोमेट्रिक साइन-इन रद्द कर दिया गया।';

  @override
  String get biometricFailedError =>
      'बायोमेट्रिक सत्यापन विफल रहा। कृपया मैन्युअल रूप से साइन-इन करें।';

  @override
  String get biometricPasswordDialogTitle => 'अपना पासवर्ड दर्ज करें';

  @override
  String get biometricPasswordDialogBody =>
      'बायोमेट्रिक साइन-इन के लिए इसे सुरक्षित रूप से एन्क्रिप्ट करने हेतु अपना पासवर्ड एक बार दर्ज करें।';

  @override
  String get biometricPasswordIncorrectError =>
      'गलत पासवर्ड। कृपया पुनः प्रयास करें।';

  @override
  String get deleteAccount => 'खाता हटाएं';

  @override
  String get deleteAccountDialogTitle => 'क्या आप अपना खाता हटाना चाहते हैं?';

  @override
  String get deleteAccountDialogBody =>
      'इससे आपका खाता, विशलिस्ट, कार्ट और बुकिंग प्रोफ़ाइल स्थायी रूप से हट जाएंगे। इसे पूर्ववत नहीं किया जा सकता।';

  @override
  String get deleteAccountConfirm => 'खाता हटाएं';

  @override
  String get deletingAccountOverlay => 'खाता हटाया जा रहा है...';

  @override
  String get deleteAccountSuccessToast => 'आपका खाता हटा दिया गया है।';

  @override
  String get deleteAccountFailed =>
      'आपका खाता हटाया नहीं जा सका। कृपया पुनः प्रयास करें।';

  @override
  String get reauthRequiredTitle => 'अपनी पहचान की पुष्टि करें';

  @override
  String get reauthPasswordBody =>
      'आपकी सुरक्षा के लिए, खाता हटाने की पुष्टि करने हेतु अपना पासवर्ड दर्ज करें।';

  @override
  String get reauthGoogleBody =>
      'आपकी सुरक्षा के लिए, खाता हटाने की पुष्टि करने हेतु Google से पुनः साइन-इन करें।';
}
