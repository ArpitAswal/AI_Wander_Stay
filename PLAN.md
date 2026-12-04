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
