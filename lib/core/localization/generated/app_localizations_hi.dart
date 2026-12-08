// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'वंडरस्टे';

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
  String get signUpSubtitle => 'एक मिनट में वंडरस्टे से जुड़ें।';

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
  String get newToWanderStay => 'वंडरस्टे पर नए हैं?';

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
}
