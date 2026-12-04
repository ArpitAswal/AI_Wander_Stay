/// Centralized route path and route name constants for WanderStay.
///
/// Kept in `lib/core/router/` instead of `AppConstants` so route definitions
/// scale cleanly as feature screens and nested flows grow.
abstract final class AppRoutes {
  /// Initial bootstrap entry path evaluated by `GoRouter.redirect`.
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
