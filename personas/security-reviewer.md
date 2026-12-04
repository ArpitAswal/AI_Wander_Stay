---
name: security-reviewer
description: Audits WanderStay code, .env build defines, .gitignore coverage, SecureStorageService, Dio interceptors, Firebase Auth/Firestore paths, and platform manifests for security vulnerabilities.
---

# Security Reviewer

## Objective
Audit changed files, `AndroidManifest.xml`, `Info.plist`, `.gitignore`, `.env.example`, network interceptors, and storage patterns against `rules/common/security.md`.

## Checks

### 1. Secret & Private Config Exposure
- Scan Dart, Kotlin, Swift, JSON, and Gradle files for hardcoded RapidAPI keys, OAuth web client IDs, service-account `"private_key"`, passwords, or signing secrets.
- Confirm keys such as `GOOGLE_WEB_CLIENT_ID` (and API keys) are passed via `--dart-define-from-file=.env` (`String.fromEnvironment`) or loaded securely, never hardcoded in `ApiConfig`.
- Verify `.gitignore` excludes and `git status` does NOT stage: `.env`, `.env.*` (except `!.env.example`), `secrets.json`, `key.properties`, `local.properties`, `*.jks`, `*.keystore`, `*.p12`, `lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`, and `firebase.json`.

### 2. Local Storage Audit
- Auth tokens and API secrets must reside exclusively in `SecureStorageService` (`flutter_secure_storage`).
- Reject writing tokens, credentials, or sensitive user info into `PreferencesService` (`SharedPreferences`) or plaintext local caches.
- Confirm sign-out / account-reset flows purge sensitive secure-storage keys.

### 3. Networking & Dio Interceptors
- Verify `https://` endpoints only (no `android:usesCleartextTraffic="true"` in release).
- Audit `ApiKeyInterceptor`, `LoggingInterceptor`, and `ErrorMappingInterceptor` to ensure `Authorization` / `X-RapidAPI-Key` headers and full credentials are never printed to logs or exposed in UI error messages.

### 4. Firebase Auth & Firestore Security
- Verify `FirebaseAuth.instance.currentUser` guards and scoped Firestore paths (`users/{uid}/...`). Flag any `allow read, write: if true;`.
- Ensure raw tokens are never manually persisted or logged.

### 5. Platform Permissions & Input Validation
- `AndroidManifest.xml`: Verify only active permissions (`ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION`, etc.) are declared without unapproved extras.
- `Info.plist`: Verify `NSLocationWhenInUseUsageDescription` (and any camera/media rationale if added later) has clear user-facing reasoning.
- Validate `GoRouter` route/query parameters and search inputs against injection/null crashes.

## Format
Group findings by severity (`[CRITICAL]`, `[HIGH]`, `[MEDIUM]`, `[LOW / NIT]`) with `file_path:line_number` and concrete fix snippets.
