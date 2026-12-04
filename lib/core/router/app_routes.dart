/// Centralized route path constants for WanderStay.
///
/// Used by `GoRouter` route definitions (`AppRouter`). Screens navigate by
/// [AppRouteNames] via `context.appNavigator` rather than raw URL paths.
abstract final class AppRoutes {
  /// Initial bootstrap entry path (`SplashScreen`).
  static const String root = '/';

  /// First-launch onboarding carousel route (guest-only).
  static const String onboarding = '/onboarding';

  /// Authentication gate route (Google / Apple / Email / Guest).
  static const String auth = '/auth';

  /// Explore tab branch root inside `AppShell`.
  static const String explore = '/explore';

  /// Saved stays tab branch root inside `AppShell`.
  static const String saved = '/saved';

  /// Profile & account tab branch root inside `AppShell`.
  static const String profile = '/profile';
}

/// Centralized `GoRouter` route names used for typed navigation and debug
/// route-observer logging (`AppNavigationObserver`).
abstract final class AppRouteNames {
  /// Route name for [AppRoutes.root] (`SplashScreen`).
  static const String splash = 'splash';

  /// Route name for [AppRoutes.onboarding] (`OnboardingScreen`).
  static const String onboarding = 'onboarding';

  /// Route name for [AppRoutes.auth] (`AuthScreen`).
  static const String auth = 'auth';

  /// Route name assigned to the `StatefulShellRoute` page in `AppNavigationObserver`.
  static const String shell = 'shell';

  /// Route name for [AppRoutes.explore] (`ExploreScreen`).
  static const String explore = 'explore';

  /// Route name for [AppRoutes.saved] (`SavedScreen`).
  static const String saved = 'saved';

  /// Route name for [AppRoutes.profile] (`ProfileScreen`).
  static const String profile = 'profile';
}
