# Common Application Security Rules

## 1. Secrets & Repository Hygiene
- **Zero Hardcoded Secrets**: Never hardcode API keys (RapidAPI, OAuth web client IDs, Firebase server keys), tokens, passwords, or signing keystores (`.jks`, `.keystore`, `.p12`, `.pem`) inside Dart or native source files.
- **Build-Time & Gitignored Secrets**: Supply build-time keys via `--dart-define-from-file=.env` (using `.env.example` as the template). Keep `.env`, `.env.*` (except `!.env.example`), `secrets.json`, `key.properties`, `local.properties`, `lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`, and `firebase.json` untracked per `.gitignore`.
- **Public Binary Assumption**: Treat compiled mobile binaries as inspectable. Never ship admin or private backend secrets inside client code.

## 2. Secure Local Storage
- **Sensitive Credentials & Tokens**: Store auth tokens and sensitive API credentials exclusively via `SecureStorageService` (`flutter_secure_storage` backed by Android Keystore / iOS Keychain).
- **Preferences Separation**: Use `PreferencesService` (`SharedPreferences`) strictly for non-sensitive flags and preferences (theme mode, locale, currency, onboarding state) — never for passwords, session tokens, or API secrets.
- **Session Cleanup**: On sign-out or account deletion, clear `SecureStorageService` keys and reset cached user state cleanly.

## 3. Networking & API Hygiene
- **HTTPS Only**: Enforce `https://` for all API endpoints; never enable `android:usesCleartextTraffic="true"` in release manifests.
- **Header & Log Redaction**: Inject keys/tokens inside `ApiKeyInterceptor` (`lib/core/network/interceptors/`) and ensure `LoggingInterceptor` redacts sensitive headers (`Authorization`, `X-RapidAPI-Key`, tokens) before logging.
- **Defensive Error Mapping**: Never expose raw API keys, stack traces, or internal endpoint URLs in user-facing error banners (`ErrorMappingInterceptor` → `ApiException`).

## 4. Firebase Auth & Cloud Data Access
- **Authenticated Ownership**: Require `request.auth != null && request.auth.uid == uid` in Firestore rules for all user-scoped paths. Never ship `allow read, write: if true;`.
- **Auth Token Lifecycle**: Let Firebase Auth SDK manage ID token refreshes; verify email/auth state cleanly before accessing protected routes or documents.

## 5. Platform Permissions & Input Validation
- **Minimal Permissions**: Declare only active feature permissions (e.g., `ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION` in `AndroidManifest.xml`, and `NSLocationWhenInUseUsageDescription` in `Info.plist`).
- **Input & Route Validation**: Validate and sanitize user search inputs, form fields, and `GoRouter` path/query parameters before dispatching API or persistence calls.
