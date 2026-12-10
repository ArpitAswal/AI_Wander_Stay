# WanderStay — Project Roadmap & Implementation Plan

## Phase 0: Foundations & Project Setup
- [x] Initialize clean Flutter project (`wanderstay`)
- [x] Configure `pubspec.yaml` with commented dependencies (`Dio`, `flutter_bloc`, `go_router`, `get_it`, `flutter_native_splash`, `shared_preferences`, `flutter_secure_storage`, etc.)
- [x] Set up `assets/` directory structure (`assets/app_images/`, `assets/app_fonts/plus_jakarta_sans/`, plus `AppAssets` in `lib/core/constants/app_assets.dart`)
- [x] Configure native splash screen (`flutter_native_splash.yaml`) + `FlutterNativeSplash.preserve/remove` + Flutter `SplashScreen`
- [x] Implement centralized core utils in `lib/core/`:
  - [x] `AppColors`, `AppTheme` (Material 3 Light/Dark), & `AppGlassTheme` (`ThemeExtension`)
  - [x] `AppTextStyles` (15 M3 baseline type-scale tokens with global `Jakarta` font)
  - [x] `AppConstants` (UI/glass scalars, M3 breakpoints, transition defaults)
  - [x] `AppExtensions` (`BuildContext` theme, orientation, 5 M3 window-size classes with enums in `lib/core/enums/window_size_enums.dart`, `context.appNavigator`, `String` helpers)
  - [x] `AppLocalization` (English `en` & Hindi `hi` ARB `flutter gen-l10n`)
- [x] Configure `GoRouter` base skeleton (`AppRouter.create` factory in `get_it`, `errorBuilder` fallback, `AppRoutes`/`AppRouteNames`, `AppNavigator`/`GoRouterAppNavigator`, `AppTransition`/`AppTransitionPageBuilder`, `AppNavigationObserver`, `AppShell` with Mobile `NavigationBar` vs Tablet `NavigationRail`, and bare placeholder screens)

## Phase 1: Onboarding Flow ✅
- [x] Native splash and Flutter `SplashScreen` route
- [x] `PreferencesService` key for `onboarding_completed` (local only + `android:allowBackup="false"`)
- [x] First-launch decision: show onboarding when the flag is missing or unreadable
- [x] Onboarding carousel (`OnboardingCubit`)
- [x] Stacked layout: phone and tablet portrait (tablet content max width 560, Skip in a fixed top row, primary button pinned)
- [x] Split layout: tablet landscape, width ≥ 600 (6:5 hero and content, content max width 440, button pinned)
- [x] Narrow-landscape fallback to stacked when the content pane is under 320dp (optional)
- [x] Onboarding images (`assets/app_images/`) and copy in `AppLocalization`
- [x] Handoff to `/auth` with fade transition (placeholder screen allowed)

## Phase 2: Authentication ✅
- [x] Firebase packages (`firebase_core`, `firebase_auth`, `cloud_firestore`)
- [x] Auth Gate (`AuthScreen` / `AuthGateCard`) with `from` redirect preservation and modal close behavior
- [x] Email sign-up and sign-in (`FirebaseAuthRepositoryImpl`, `SignUpCubit`, `SignInCubit`, `SignUpScreen`, `SignInScreen`)
- [x] "Remember me" credential persistence (`PreferencesService` flag/email + `SecureStorageService` encrypted password)
- [x] `PasswordPolicy` and `AppValidators`
- [x] `SessionCubit` (`guest`, `unverified`, `verified`), `signOut` (`onSignOutCleanup`), `refreshUser`, `discardUnverifiedAccount`
- [x] `RouterRefreshStream`, `AppRouteGuard`, auth routes (`/auth`, `/auth/sign-in`, `/auth/sign-up`, `/auth/sign-in/forgot`, `/verify-email`, `/legal/:document`)
- [x] Startup bootstrap three-state onboarding read and Keychain reconciliation (`main.dart` + `SessionCubit.bootstrap`)
- [x] Forgot password (`ForgotPasswordCubit`, `ForgotPasswordScreen`, 60 s resend cooldown)
- [x] Email verification (`EmailVerificationCubit`, `EmailVerificationScreen`, reload on resume and button, 60 s resend cooldown, 3 min spam hint, discard/sign-out fallback)
- [x] Legal screen (`LegalDocumentScreen` rendering Terms & Privacy from markdown)
- [x] Profile sign-out with confirmation dialog (`AppConfirmDialog`)
- [x] Centralized UX primitives (`AppTextField`, `LoadingOverlay`, `MessageUtils`, `AppButtonExtensions`)

## Phase 2.5: App Settings & Dual-Database User Profile ✅
- [x] `AppSettingsCubit` (theme and language, persisted, read synchronously before `runApp`)
- [x] `PreferencesService` keys for theme (`settings.theme_mode`) and locale (`settings.locale`)
- [x] Hindi font (`NotoSansDevanagari`) and localized error keys (`AuthErrorKey`, `ProfileSyncErrorKey`) across auth & profile screens
- [x] Profile preferences & identity UI (`ProfileScreen`, `ProfileUserCard`, theme segmented button, language sheet, `package_info_plus` version footer)
- [x] Dual-database user profile persistence (`Cloud Firestore` `users/{uid}` via `FirestoreUserDao` + on-device `SQLite` via `sqflite` / `LocalDatabaseService` / `LocalUserDao`)
- [x] `UserProfileRepository` & app-wide `UserProfileCubit` (cache-first sync, non-destructive merge, sign-out local wipe, account-discard cloud+local delete)
- [x] `ProfileUserCard` avatar `photoUrl` with initials fallback + localized linked provider chips (`Email` / `ईमेल`, `Google`)
- [x] Actionable sync/permission error surfacing (`AuthErrorBanner` + `MessageUtils` toasts with `support@wanderstay.app` contact)

## Phase 3: Social Login 🚧
- [x] Google Sign-In (`google_sign_in`, `GoogleSignInClientImpl`, `SocialAuthCubit`, `SocialAuthSection`) with in-memory pending-link handling (`account-exists-with-different-credential` -> `linkWithCredential`) and provider sign-out parity
- [x] iOS Google Sign-In native setup (`GoogleService-Info.plist` + `REVERSED_CLIENT_ID` URL scheme in `ios/Runner/Info.plist`)
- [ ] Android Google Console SHA-1/SHA-256 fingerprint registration + refreshed `google-services.json` (`client_type: 1`), Firestore Console `users/{uid}` rules update, and live device verification
- [-] Sign in with Apple (intentionally deferred until an Apple Developer account is available; mandatory on iOS App Store if Google is offered)
