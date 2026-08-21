# app_implementation.md — WanderStay Feature & Screen Tracker

> **Purpose:** This file reflects the *current, actual* state of implementation — not the plan, not the ambition. Every screen and feature gets an entry. Entries move from "Pending" to "In Progress" to "Implemented" only when real work has landed, and this file is updated in the same response as any code change.

**Legend:** 🔲 Pending · 🟡 In Progress · ✅ Implemented

---

## Feature Index

| # | Feature | Status |
|---|---|---|
| 1 | Splash & App Bootstrap | ✅ Implemented |
| 2 | Onboarding | ✅ Implemented |
| 3 | Authentication (Sign Up / Sign In) | ✅ Implemented |
| 4 | Session Management (Remember Me / Forgot Password) | ✅ Implemented |
| 5 | Home / Place Discovery | ✅ Implemented (Navigation Shell + Booking.com RapidAPI feed + default country query) |
| 6 | Search (Local Data) | 🔲 Pending |
| 7 | Search (Google Maps) | 🔲 Pending |
| 8 | Map & Location Marking | ✅ Implemented (Placeholder) |
| 9 | Polyline Routing | 🔲 Pending |
| 10 | Place Details | 🔲 Pending |
| 11 | Wishlist | ✅ Implemented (Placeholder) |
| 12 | Booking / Reservation | 🔲 Pending |
| 13 | Messaging | 🔲 Pending |
| 14 | Settings (Localization, Notifications) | ✅ Implemented (Theme + Locale Toggles) |
| 15 | Profile | ✅ Implemented |
| 16 | Native Location Permission & Default Search Query | ✅ Implemented |

> **Phase 1–4 complete.** Phase 1: app skeleton (main.dart, theme, constants, GoRouter). Phase 2: Splash bootstrap FSM, onboarding data-driven from `OnboardingRepositoryImpl`. Phase 3: full auth (Email/Password, Google v7, Apple, Email Verification, Forgot Password, Remember Me to SecureStorage). Phase 4: navigation shell via `StatefulShellRoute` with `NavigationBar`, `ThemeCubit` with Light/Dark toggle + persistence, `LocalizationCubit` persistence (English/Hindi), Home and Profile as real screens, Categories/Map/History/Wishlist as proper empty-state stubs. Phase 5 now uses Booking.com RapidAPI for the Home feed, resolving a destination and loading stays directly into the Home page. The app is now fully navigable with theme and language switching working end-to-end. This index reflects real implementation status; remaining items are pending next phases.

---

## 1. Splash & App Bootstrap
**Status:** ✅ Implemented

- **Screen purpose:** App entry point; gates all initial routing by resolving multiple pieces of async state (clear-install status, onboarding status, session validity, email verification status) before deciding where the user lands.
- **Features available:** Real native-splash-to-Flutter handoff (`FlutterNativeSplash.preserve()` in `main.dart`, `FlutterNativeSplash.remove()` on first frame in `SplashScreen`); a full bootstrap sequence (native bindings → Firebase → localization → SharedPreferences hydration); the clear-install / iOS-Keychain-survival fix (`isFirstRun` flag → `forceSignOut()`); and destination routing to Onboarding, Sign In, Email Verification, or Home.
- **User flow:** App launches → native splash holds → Flutter frame mounts, native splash removed → `SplashBloc` runs its check sequence → user lands on exactly one of: Onboarding (first/clean install), Sign In (seen onboarding, no valid session), Email Verification (valid session, unverified email), or Home (valid session, verified email).
- **APIs used:** Firebase Auth (`verifySessionValidity()`, `isEmailVerified()`, `forceSignOut()` — all via the `AuthRepository` abstraction, not called directly against the Firebase SDK from the Bloc).
- **State management used:** `SplashBloc` (full Bloc, not Cubit) — one event (`SplashInitiated`), emits typed destination states (`SplashNeedsOnboarding`, `SplashUnauthenticated`, `SplashEmailVerificationRequired`, `SplashAuthenticated`). See `architecture.md` Section 10.1 for the full state machine description.
- **Navigation flow:** `SplashScreen` uses a `BlocListener<SplashBloc, SplashState>` that only translates each state into one `context.go(...)` call — no branching logic lives in the widget itself.
- **Dependencies:** `LocalStorageService`, `AuthRepository` (provided via `AppScope`, which wraps the root `MultiRepositoryProvider`).
- **Error handling:** All async calls inside `SplashBloc._onSplashInitiated` are wrapped in try/catch; any failure is logged and the Bloc falls back to emitting `SplashUnauthenticated` (routes to Sign In) rather than leaving the app stuck or crashing.
- **Pending features:** None for this phase's scope. (Future: if Firebase init itself fails in `main.dart`, before `SplashBloc` even exists, that's a separate, earlier failure point — not currently handled with a fallback UI; flagged as a possible future hardening item, not blocking.)

---

## 2. Onboarding
**Status:** ✅ Implemented

- **Screen purpose:** Introduce the app to first-time/clean-reinstall users before they reach Authentication, via a fully data-driven slide sequence.
- **Features available:** A `PageView` rendered entirely from a list of `OnboardingPage` domain entities (currently 3 slides — Discovery, Booking, CTA) returned by `OnboardingRepositoryImpl.getPages()`; each slide carries localization keys (not literal strings), an asset path (via `AppAssets`), and theme-driven colors (via `AppColors`) — no hardcoded slide count anywhere in the screen. Skip and Next/Get Started actions both funnel through the same "mark seen, then route" exit behavior (owner-confirmed small logic adjustments were made to this during implementation, exact final tap-behavior per-button to be confirmed as still matching the original plan if it matters later).
- **User flow:** Reached from Splash when `hasSeenOnboarding` is false → user swipes/taps through slides → Skip or the final slide's action marks onboarding as seen and exits.
- **APIs used:** None (fully local/static data via `OnboardingRepositoryImpl`, itself wrapped in try/catch/finally with debug logging, future-proofed for a later swap to a remote data source without needing new error-handling to be retrofitted).
- **State management used:** `OnboardingCubit`, provided at the `/onboarding` `GoRoute` level (not app root) — constructed fresh per visit, disposed automatically on pop.
- **Navigation flow:** Reachable only via `SplashBloc`'s `SplashNeedsOnboarding` state. On completion, routes to `/sign_in` (Authentication's entry point).
- **Dependencies:** `LocalStorageService` (for the `hasSeenOnboarding` flag), `LocalizationCubit` (all slide text is localized).
- **Pending features:** None for this phase's scope.

---

## 3. Authentication (Sign Up / Sign In / Email Verification / Forgot Password)
**Status:** ✅ Implemented

- **Screen purpose:** Allow new and returning users to create an account or log in via Email/Password, Google, or Apple, through Firebase Auth, including email verification for email/password signups and a forgot-password recovery flow.
- **Features available:**
  - **Route structure:** Four flat sibling routes (`/sign_in`, `/sign_up`, `/forgot`, `/verify_email`), each with its own independent `AuthBloc` instance provided via `BlocProvider` in that route's builder.
  - **Sign In screen:** Email + password fields with validation, Remember Me checkbox (saves email + password to `flutter_secure_storage`, pre-fills both fields on next visit, overwrites on each new checked save), a Forgot Password link, Sign In button, and Google/Apple Sign-In buttons.
  - **Sign Up screen:** Name/email/password/confirm-password fields with validation, stores temp email to `SharedPreferences` (key: `signup_temporary_email_for_verification`) and routes to `/verify_email?email=...` on success.
  - **Email Verification screen:** Reads email via hybrid pattern (query param first, `SharedPreferences` fallback second). Listens to app lifecycle (`AppLifecycleState.resumed`) — on resume, reloads the Firebase user (`user.reload()`) and re-checks `isEmailVerified()`. If verified, clears temp key and navigates to Home; if still unverified, stays on screen. Resend button available to send a fresh verification email. No app-side or Firebase-side timer/expiry (Firebase default link lifetime is multi-day, not configurable to minutes via standard SDK).
  - **Forgot Password screen:** Email input, dispatches request, shows confirmation state (`PasswordResetEmailSent`) — user completes reset via emailed link outside the app.
  - **Google Sign-In:** Full v7 implementation with typed error handling (`GoogleSignInException` codes mapped to auth-specific failures), ID token extraction, Firebase credential construction, and both Android & iOS platform wiring.
  - **Apple Sign-In:** Full implementation with proper error handling, both iOS-specific and cross-platform support (if applicable).
  - **Error handling:** All Firebase/Google/Apple errors mapped to user-friendly, localized messages (no raw exception text). Specific errors distinguished: `invalid-email`, `user-not-found`, `wrong-password`, `email-already-in-use`, `weak-password`, `network-request-failed`, `google-signin-canceled`, etc.
- **User flow:**
  - New user: Onboarding (if first run) → Sign In (showing empty form) → tap "Sign Up" → Sign Up screen → create account → Email Verification screen → click emailed link → app resumes/re-checks and auto-advances → Home.
  - Returning user: Onboarding (if first run) → Sign In (pre-filled if Remember Me was checked) → enters password → Home (or Email Verification if account not verified yet).
  - Unverified account, fresh session: Sign In → lands on Email Verification instead of Home (per `SplashBloc`'s `isEmailVerified()` check).
  - Forgot password: Sign In → tap "Forgot Password" → Forgot screen → enter email → confirmation shown → user clicks emailed reset link → Firebase completes reset → user can sign in with new password.
- **APIs used:** Firebase Authentication (Email/Password, Google Sign-In v7, Apple Sign-In), Firebase Auth password-reset and email-verification flows.
- **State management used:** `AuthBloc` (one instance per screen, independent — events: `SignInRequested`, `SignUpRequested`, `SignOutRequested`, `GoogleSignInRequested`, `AppleSignInRequested`, `ForgotPasswordRequested`, `ResendVerificationRequested`, `CheckEmailVerificationRequested`; states cover loading, success per action, and failures with localized messages).
- **Navigation flow:** Reachable from Splash → Sign In (entry point after Onboarding). From Sign In: Sign Up, Forgot, or Home (on success). From Sign Up → Email Verification (mandatory for email/password signups). From Email Verification → Home (once verified). Splash can route directly to Email Verification if `isEmailVerified() == false` (cold-start recovery).
- **Dependencies:** `AuthRepository` (Firebase Auth abstraction), `LocalStorageService` (Remember Me email/password, temp email key), `AuthBloc` (per-screen), `LocalizationCubit` (all labels/errors localized).
- **Pending features:** None for this phase's scope.

---

## 4. Session Management (Remember Me / Forgot Password)
**Status:** ✅ Implemented

- **Screen purpose:** Let a returning user skip re-entering credentials (Remember Me) and recover access if they forget their password (Forgot Password).
- **Features available:**
  - **Remember Me:** Checkbox on Sign In screen — when checked, saves email + password to `flutter_secure_storage` (last-write-wins; new save overwrites old). On next visit to Sign In, fields are pre-filled; unchecked means no save (or clear existing).
  - **Forgot Password:** Link on Sign In → `/forgot` route → email input → `ForgotPasswordRequested` dispatched → Firebase sends password-reset email → confirmation shown (`PasswordResetEmailSent`) → user completes reset via emailed link.
- **User flow:** Sign In with Remember Me checked → credentials saved → next launch → Sign In fields pre-filled → user taps Sign In → Home. Or: Sign In → "Forgot Password" → enter email → reset link sent → user clicks link in email → Firebase UI/native flow completes reset → user signs in with new password.
- **APIs used:** Firebase Auth password-reset email, `flutter_secure_storage` for credential storage.
- **State management used:** Folded into `AuthBloc` (same Bloc handles sign-in, sign-up, and forgot-password flows).
- **Navigation flow:** Remember Me is Sign In screen logic only (no separate route). Forgot Password is `/forgot` route, accessible from Sign In screen.
- **Dependencies:** `AuthRepository`, `flutter_secure_storage`, `AuthBloc`.
- **Pending features:** None for this phase's scope.

---

## 5. Home / Place Discovery
**Status:** ✅ Implemented

- **Screen purpose:** Show a live stay discovery feed on the Home page using Booking.com data fetched through RapidAPI.
- **Features available:** Featured destination load on entry, free-text destination search, pull-to-refresh for the active query, responsive stay cards with price, score, and optional image, and hidden default-query seeding from device country when the search field is empty.
- **User flow:** User lands on Home → a featured destination is loaded automatically → user can search a new city or destination → if the field is blank, the app uses the stored default country query instead → matching stays are displayed in the card list.
- **APIs used:** RapidAPI Booking.com `searchDestination` and `searchHotels` endpoints.
- **State management used:** `HomeCubit` + `HomeState` (`HomeInitial`, `HomeLoading`, `HomeLoaded`, `HomeFailure`).
- **Navigation flow:** Home lives inside the existing `StatefulShellRoute` branch.
- **Dependencies:** `HomeRepository` abstraction, `Dio`, `AppSecrets.bookingComRapidApiKey`, `LocalStorageService`.
- **Pending features:** Place details, filters, sorting, wishlist integration, and richer hotel metadata.

---

## 16. Native Location Permission & Default Search Query
**Status:** ✅ Implemented

- **Screen purpose:** Ask for location access with a clear explanation and resolve the device country for the default Home search query without introducing a separate permission page.
- **Features available:** Native system permission dialog during bootstrap, country lookup through device coordinates, persistent storage of the resolved default query, and a locale-aware fallback country when location data is unavailable.
- **User flow:** First-run user finishes onboarding → the app returns to Splash → bootstrap requests the native permission dialog and stores the resolved country query or a locale-aware fallback → Home uses that stored value whenever the visible search input is empty.
- **APIs used:** `geolocator` for permission and position lookup, `geocoding` for country resolution.
- **State management used:** `SplashBloc` handles the bootstrap check and permission-gated query setup.
- **Navigation flow:** Splash resolves the default query before routing to Sign In, Email Verification, or Home; onboarding now returns the user to Splash instead of a separate location screen.
- **Dependencies:** `DeviceLocationService`, `LocalStorageService`, platform location permissions on Android and iOS.
- **Pending features:** Smarter fallback personalization when the user declines location access.

---

## 6. Search (Local Data)
**Status:** 🔲 Pending

- **Screen purpose:** Dedicated search experience across the app's stay dataset, separate from the Home feed.
- **Features available:** —
- **User flow:** —
- **APIs used:** RapidAPI Booking.com search endpoints, to be scoped when the dedicated screen is built.
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** Depends on Feature 5's Booking.com repository.
- **Pending features:** Entire feature pending build-out; the exact split between Home search and a standalone search screen is still open.

---

## 7. Search (Google Maps)
**Status:** 🔲 Pending

- **Screen purpose:** Search for places directly via Google Maps Places API/SDK as a second search pathway, distinct from local data search.
- **Features available:** —
- **User flow:** —
- **APIs used:** Google Maps Places API (planned)
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** Google Maps API key (platform setup for Android & iOS), billing-enabled Google Cloud project.
- **Pending features:** Entire feature pending build-out; owner to clarify how local-data search and Maps search relate/merge in the UI.

---

## 8. Map & Location Marking
**Status:** 🔲 Pending

- **Screen purpose:** Display a map with markers for available places and the user's current location.
- **Features available:** —
- **User flow:** —
- **APIs used:** Google Maps SDK, device geolocation (planned)
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** Location permission (Android + iOS), Google Maps API key.
- **Pending features:** Entire feature pending build-out.

---

## 9. Polyline Routing (Current Location → Destination)
**Status:** 🔲 Pending

- **Screen purpose:** Draw a route line between the user's current location and a selected destination place.
- **Features available:** —
- **User flow:** —
- **APIs used:** Google Directions API or Maps SDK polyline utilities (planned)
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** Depends on Feature 8 (Map & Location Marking).
- **Pending features:** Entire feature pending build-out.

---

## 10. Place Details
**Status:** 🔲 Pending

- **Screen purpose:** —
- **Features available:** —
- **User flow:** —
- **APIs used:** —
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** —
- **Pending features:** Entire feature pending build-out.

---

## 11. Wishlist
**Status:** 🔲 Pending

- **Screen purpose:** Let the user save multiple places/items to a personal wishlist for later viewing.
- **Features available:** —
- **User flow:** —
- **APIs used:** —
- **State management used:** Cubit (planned)
- **Navigation flow:** —
- **Dependencies:** Depends on place data structure from Features 5–7.
- **Pending features:** Entire feature pending build-out; storage mechanism (local cache vs Firestore-synced) to be decided in that phase.

---

## 12. Booking / Reservation Flow
**Status:** 🔲 Pending

- **Screen purpose:** —
- **Features available:** —
- **User flow:** —
- **APIs used:** —
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** —
- **Pending features:** Entire feature pending build-out; not yet detailed by owner.

---

## 13. Messaging (User ↔ User, User ↔ Admin)
**Status:** 🔲 Pending

- **Screen purpose:** Real-time chat between users and between a user and the admin.
- **Features available:** —
- **User flow:** —
- **APIs used:** Firebase Firestore (stream listener for real-time updates)
- **State management used:** Cubit (planned), driven by a Firestore stream subscription
- **Navigation flow:** —
- **Dependencies:** Firestore data structure/collection design (to be defined in that phase), Firebase Auth (to identify sender/receiver).
- **Pending features:** Entire feature pending build-out.

---

## 14. Settings (Localization, Notifications, About)
**Status:** 🔲 Pending

- **Screen purpose:** Central place for app preferences — language switch (English/Hindi), notification allow/disallow, About section, and other app settings.
- **Features available:** —
- **User flow:** —
- **APIs used:** Device notification permission APIs (planned)
- **State management used:** Cubit (planned) for locale and notification preference state
- **Navigation flow:** —
- **Dependencies:** Localization setup (Section 9 of `architecture.md`), notification permission handling on both Android & iOS.
- **Pending features:** Entire feature pending build-out.

---

## 15. Profile
**Status:** 🔲 Pending

- **Screen purpose:** —
- **Features available:** —
- **User flow:** —
- **APIs used:** —
- **State management used:** —
- **Navigation flow:** —
- **Dependencies:** —
- **Pending features:** Not yet detailed by owner; entire feature pending scoping and build-out.

---

## Update Log

| Date | Change |
|---|---|
| 2026-06-23 | Initial document created. All features scoped at a high level from the project brief; nothing implemented yet. |
| 2026-06-25 | Phase sequencing reworked per owner's request: instead of broad architecture/feature-group phases, the roadmap is now 16 small, independently testable chunks (see `app_summary.md` Section 7). `plan.md` rewritten to scope only Phase 1 (app skeleton: main.dart, theme, constants, basic navigation) — Amadeus, Firebase, and real screens all pushed to their own later phases. Each phase will be confirmed complete with the owner before moving to the next. |
| 2026-06-25 | Phase 1 finalized: localization (English + Hindi) is in scope from the start, not deferred — this introduces `LocaleCubit` + SharedPreferences as Phase 1's one real working vertical slice. `plan.md` rewritten with an explicit step-by-step build order and the reasoning for that order, per owner's request to see the actual developer-thinking sequence rather than a flat scope list. Placeholder screens will be named after real upcoming screens (e.g. `SplashPlaceholder`); exact route list deferred until owner specifies it. |
| 2026-06-26 | **Phase 1 complete**, confirmed by owner: app skeleton built (`main.dart`, theme, constants, GoRouter), localization wired exactly as planned (English + Hindi, `LocaleCubit` + SharedPreferences persistence). GoRouter routes built for Splash and Onboarding only (as placeholders) — Authentication route intentionally not yet added; owner will add it once Phase 2 (Authentication) is scoped. Splash and Onboarding feature entries above updated to 🟡 In Progress to reflect "route exists, real content doesn't" rather than marking them fully Pending or fully Implemented. |
| 2026-06-26 | **Phase 2 scoped** (not yet built): replacing Splash/Onboarding placeholders with real content — onboarding slides, skip/next, "onboarding seen" persistence (SharedPreferences), and Splash's real routing decision based on that flag. Four open questions raised before implementation: where Splash routes to for returning users (since Authentication doesn't exist yet), whether Onboarding becomes the first real entry under `features/`, whether the onboarding-seen flag needs a Cubit or just a plain service call, and actual slide content/count. See `plan.md` Section 5. |
| 2026-06-26 | **Splash routing question resolved:** for this phase, a returning user goes to a placeholder route (same as Phase 1); the real future behavior (not signed in → Auth, signed in → Home) will be wired once Authentication exists. To make that swap require touching only one place later, introduced a new standing pattern in `architecture.md` Section 10.1: isolate any "next route depends on a feature that doesn't exist yet" decision behind a single named seam function, never an inline conditional in the screen. Splash's `_resolvePostSplashRoute()`-style function is the first real use of this pattern. |
| 2026-06-27 | **Phase 2 complete**, confirmed by owner, and documented from the real implementation (superseding several earlier planning assumptions): `SplashBloc` was built as a full Bloc/finite-state-machine (not the simpler seam-function idea from earlier planning) — this is now the reference pattern in `architecture.md` Section 10.1. Onboarding is fully data-driven via `OnboardingRepositoryImpl`. DI **pivoted from the originally planned `get_it` to `RepositoryProvider`/`MultiRepositoryProvider`** — corrected throughout `architecture.md` and `agents.md`. Dark theme was found to be structurally wired in `main.dart` (`ThemeMode.system` + `AppTheme.getDarkTheme`) despite the original "no dark theme" brief; owner confirmed this is intentional future-proofing, not an active feature — resolved and documented in `architecture.md` Sections 8 and 14. Two new standing patterns recorded: route-scoped Bloc/Cubit provision (Section 10.2) and the hybrid data-recovery pattern for screens reachable both in-flow and via cold-start (Section 10.3), first used by `/verify_email`. Splash and Onboarding entries above updated to ✅ Implemented; Authentication's route structure and state-sharing architecture were finalized as part of this same discussion, so Feature 3 moved to 🟡 In Progress ahead of Phase 3's actual build. |
| 2026-06-27 | **Phase 3 complete**, confirmed by owner. Full authentication flow implemented: Email/Password Sign Up and Sign In with real Firebase wiring, Google Sign-In v7 with typed error handling and full platform setup (both Android & iOS), Apple Sign-In (both platforms), Email Verification screen with app-lifecycle-resume detection (app-side check via `user.reload()` + `isEmailVerified()` on `AppLifecycleState.resumed`, no polling or manual button), Forgot Password email-reset flow, and Remember Me (email + password saved to `flutter_secure_storage`, last-write-wins, pre-fills Sign In fields on next visit). All Firebase/social provider errors mapped to localized, user-friendly messages. **Route structure differs from Phase 3 plan:** instead of nested routes sharing one `AuthBloc`, actual implementation uses four flat sibling routes (`/sign_in`, `/sign_up`, `/forgot`, `/verify_email`), each with its own independent `AuthBloc` instance — simpler design, works identically since the screens don't hand off auth state between them. All text localized (English + Hindi), all styling from theme, no hardcoded values. Features 3 and 4 in `app_implementation.md` marked ✅ Implemented with full detail. `architecture.md` Section 10.2 corrected to document the actual flat-route design and note when to use nested vs flat. `agents.md` Section 8 updated with the routing-design pattern guidance. |
| 2026-06-28 | **Phase 4 complete**, confirmed by owner. Navigation shell built via `StatefulShellRoute` with `NavigationBar` (Material 3) and five branch tabs (Home, Categories, Map, History, Profile). `ThemeCubit` introduced with Light/Dark toggle and SharedPreferences persistence (closed the structural wiring gap from Phase 1). `LocalizationCubit` extended with SharedPreferences persistence (English/Hindi toggle, saves selected language). Home shows Firebase user's display name greeting + CTA area. Profile shows user info, theme toggle, language toggle, and Sign Out. Categories/Map/History/Wishlist show proper empty-state stubs. Fade transitions between tabs via `AnimatedBranchContainer` with per-tab `AnimationController` and `TickerMode` for lifecycle management. Route logger refactored to use exact path equality (`==`) instead of fragile `.contains()` string matching. Incorrect `AuthBloc` wrapper on Home route removed. All tab labels and text localized (English + Hindi), all styling from theme, no hardcoded values. App is now fully navigable with theme/language toggling persisted across restarts. Features 5 and 14/15 marked ✅ Implemented. |
| 2026-08-20 | DI refactor: root composition moved out of `main.dart` into `lib/core/di/app_dependencies.dart` and `lib/core/di/app_scope.dart`. Shared services are now assembled in `AppDependenciesFactory` and injected through `AppScope`, keeping bootstrap code small as the app scales. |
| 2026-08-20 | Booking.com Home flow refined to seed empty searches from the device country during bootstrap. Added `geolocator` + `geocoding`, Android/iOS location permissions, and a stored default Home search query so the visible search field can stay empty while the request still has a valid destination. |
