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

## Phase 2: Authentication
- [ ] Firebase packages (`firebase_core`, `firebase_auth`)
- [ ] `AuthRepository`, `AuthUser` (with `isEmailVerified`), `AuthFailure`, and mappers with safe defaults
- [ ] `PasswordPolicy` (6+ characters, lowercase, uppercase, digit, special character) shared by `AuthValidators` and the live checklist
- [ ] `SessionCubit` (guest, unverified, verified tiers), `signOut()`, and a user-changes stream
- [ ] `RouterRefreshStream` and `AppRouteGuard` (guest-only, verified-only, `/verify-email`, validated `from`)
- [ ] `PreferencesService.readOnboardingStatus()` three-state read, and `AppBootstrap` reconciliation that signs out only when the read succeeded and the flag is absent
- [ ] Auth gate (email, continue as guest, close button when opened with `from`)
- [ ] Sign in, sign up (`pushReplacement` between siblings), forgot password (`push`, pre-filled email)
- [ ] Email verification: reload on resume and on "I've verified", 60-second resend cooldown, "Continue browsing" with `PopScope`
- [ ] Profile sign-out with confirmation dialog, then `go` to Explore

## Phase 3: Social Login
- [ ] Google sign-in
- [ ] Sign in with Apple (requires Apple Developer account; mandatory if Google is offered on iOS)