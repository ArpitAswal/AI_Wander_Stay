/// Centralized access point for compile-time secrets and environment values
/// injected via `--dart-define-from-file=.env`.
///
/// ⚠️  NEVER hardcode real values here. All values must come from the `.env`
/// file at build/run time. The `.env` file is gitignored and must never be
/// committed to version control.
///
/// Usage (run or build the app):
///   flutter run --dart-define-from-file=.env
///   flutter build apk --dart-define-from-file=.env
///
/// Usage (in code):
///   GoogleSignIn.instance.initialize(serverClientId: AppSecrets.googleWebClientId);
abstract final class AppSecrets {
  AppSecrets._();

  /// Web OAuth Client ID (client_type 3) from google-services.json.
  /// Required by google_sign_in v7 to generate a valid Firebase-compatible
  /// ID token on Android. Injected at compile time via --dart-define-from-file.
  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );

  /// RapidAPI key used for the Booking.com DataCrawler API.
  /// This should be supplied via `--dart-define-from-file=.env`.
  static const String bookingComRapidApiKey = String.fromEnvironment(
    'RAPIDAPI_KEY',
    defaultValue: '',
  );
}
