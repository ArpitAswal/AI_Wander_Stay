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
}
