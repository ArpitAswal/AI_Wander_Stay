# WanderStay

WanderStay is a Flutter travel and stay-discovery application built with Feature-First MVVM, `flutter_bloc`, `go_router`, `get_it`, `dio`, SQLite (`sqflite`), and Firebase (Authentication + Cloud Firestore).

---

## Local Setup (Required After Cloning)

Sensitive configuration and API keys are intentionally excluded from Git via `.gitignore`. Before running the app on Android or iOS, create the following local files:

### 1. Environment Variables (`.env`)
Copy the committed template and fill in your credentials:
```bash
cp .env.example .env
```
Inside `.env`:
```env
# Google Sign-In: Web OAuth Client ID (client_type 3 from google-services.json)
GOOGLE_WEB_CLIENT_ID=your-web-client-id.apps.googleusercontent.com

# Booking.com RapidAPI Key (booking-com15 by DataCrawler)
RAPIDAPI_KEY=your-rapidapi-key-here
```

### 2. Firebase Configuration Files
Download your app config files from the **Firebase Console** (or generate them with `flutterfire configure`) and place them in the exact paths below:

| File Path | Required For | How to Create / Replace |
|---|---|---|
| `android/app/google-services.json` | Android Firebase & Google Sign-In | Download from Firebase Console → Project Settings → Your Android app (`com.example.wander_stay`) |
| `ios/Runner/GoogleService-Info.plist` | iOS Firebase & Google Sign-In | Download from Firebase Console → Project Settings → Your iOS app (`com.example.wanderStay`) and ensure it is added to the Xcode `Runner` target |
| `lib/firebase_options.dart` | Optional Dart-level Firebase init | Run `flutterfire configure` if you want to pass `options: DefaultFirebaseOptions.currentPlatform` to `Firebase.initializeApp()` in `lib/main.dart` |

### 3. Firebase CLI Config (`firebase.json`, optional)
Only needed if you deploy [firestore.rules](firestore.rules) or the deep-link fallback site in `hosting/`:
```json
{
  "firestore": {
    "rules": "firestore.rules"
  },
  "hosting": {
    "public": "hosting",
    "ignore": ["firebase.json", "**/.*", "**/node_modules/**"],
    "rewrites": [
      { "source": "**", "destination": "/index.html" }
    ]
  }
}
```
> Note: If you host deep links on your own Firebase Hosting domain, also update `AppDeepLink.webHost` (`lib/core/router/app_deep_link.dart`), `android/app/src/main/AndroidManifest.xml`, `ios/Runner/Runner.entitlements`, `hosting/.well-known/assetlinks.json` (Android SHA-256), and `hosting/.well-known/apple-app-site-association` (Apple Team ID).

---

## Running & Verifying

```bash
# Install packages and generate localizations
flutter pub get
flutter gen-l10n

# Run the app with your .env defines
flutter run --dart-define-from-file=.env

# Static analysis and test suite
flutter analyze lib test
flutter test
```
