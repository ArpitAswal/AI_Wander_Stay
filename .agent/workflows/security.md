---
description: Run a full security and readiness audit before pushing to GitHub or publishing a release.
---

1. Load `personas/security-reviewer.md` and `rules/common/security.md`.
2. Load `rules/platforms/flutter-firebase.md` if Firebase Auth or Firestore paths are in scope.
3. Execute all 5 security check categories from `personas/security-reviewer.md`:
   - **Category 1**: Secret & `.env` / Firebase config exposure (no hardcoded keys; `.env`, `secrets.json`, `firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`, `firebase.json`, keystores untracked).
   - **Category 2**: Local storage audit (`SecureStorageService` / `flutter_secure_storage` for tokens/secrets vs `PreferencesService` / `SharedPreferences` for flags only).
   - **Category 3**: Networking & Dio interceptors (HTTPS only, `ApiKeyInterceptor` / `LoggingInterceptor` header redaction, safe `ErrorMappingInterceptor` output).
   - **Category 4**: Firebase Auth & Firestore security (auth guards, scoped `users/{uid}/...` paths, no `allow read, write: if true;`).
   - **Category 5**: Platform permissions & validation (`AndroidManifest.xml` location permissions, `Info.plist` usage descriptions, `GoRouter` parameter safety).
4. Output findings grouped by `[CRITICAL]`, `[HIGH]`, `[MEDIUM]`, `[OK]` with `file_path:line_number` and fix snippets.
5. Provide a final **Go / No-Go** verdict for the push or release.
