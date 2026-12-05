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
}
