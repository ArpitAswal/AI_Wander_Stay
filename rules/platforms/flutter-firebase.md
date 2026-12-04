# Platform Extension: Firebase Auth & Firestore Conventions

> **Activation**: Apply ONLY when working on Firebase Authentication flows, Firestore cloud path naming, or Firestore security rules/queries. *(Note: Verify whether Firebase packages have been added to `pubspec.yaml` before writing SDK code.)*

## 1. Firebase Authentication Handling
- **Identity Verification Guard**: Always check `FirebaseAuth.instance.currentUser` (via an injected auth repository/datasource, never directly from UI widgets) before reading or writing user-scoped Firestore documents.
- **Auth State Propagation**: Emit explicit authentication states (`Authenticated`, `Unauthenticated`, `EmailUnverified`) through an `AuthBloc` / `AuthCubit` rather than scattering `FirebaseAuth` listeners across screens; wire redirects cleanly in `GoRouter` (`AppRouter`).
- **Token Management**: Never cache Firebase ID tokens manually in `SharedPreferences` or `Hive` — rely on the Firebase Auth SDK for automatic refresh.
- **Provider Sign-Out Parity**: When social sign-in (Google/Apple) is active alongside Firebase Auth, sign out from the social provider cleanly before calling `FirebaseAuth.signOut()`.

## 2. Firestore Cloud Path Naming Conventions
- **Consistent `snake_case` Hierarchy**: Keep Firestore collection and subcollection names plural and `snake_case`, placing user-owned data beneath the authenticated user's document so security rules remain simple and scoped:
  - User profile root: `users/{uid}`
  - User-owned subcollections:
    - `users/{uid}/saved_stays/{stayId}`
    - `users/{uid}/bookings/{bookingId}`
    - `users/{uid}/search_history/{entryId}`
  - Public/catalog read collections (if mirrored): `stays/{stayId}`, `categories/{categoryId}`
- **Centralized Path Constants**: Never hardcode collection strings inside repositories or datasources. Define all collection/document keys in a dedicated `FirestorePaths` constant class (never inside `AppConstants`, which holds scalar UI/math tokens only per `CLAUDE.md §3`).
- **DTO Separation**: Parse Firestore `DocumentSnapshot` / `Timestamp` payloads into defensive `DTO` / Firestore model mappers inside `data/` before converting to pure Dart domain entities.

## 3. Query & Security Discipline
- **No N+1 Loops**: Query scoped subcollections or use batched `whereIn` queries (respecting Firestore's limit) rather than issuing `doc.get()` inside loops.
- **Typed Error Mapping**: Catch `FirebaseException` / `FirebaseAuthException` at the datasource/repository boundary and map `e.code` (`permission-denied`, `unavailable`, `invalid-credential`, `network-request-failed`) into typed domain failures — never surface raw Firebase error strings to the UI.
- **Least-Privilege Security Rules**: Scope user writes/reads strictly with `request.auth != null && request.auth.uid == uid` and reject open `allow read, write: if true;` rules.
- **Untracked Configs**: Keep `lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`, and `firebase.json` untracked per `.gitignore`.
