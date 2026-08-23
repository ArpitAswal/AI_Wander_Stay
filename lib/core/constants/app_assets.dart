/// Centralised asset path registry for WanderStay.
///
/// Every image, icon, or animation path is declared once here as an `UPPER_SNAKE_CASE` constant so a path
/// change is a one-line edit in this file — not a grep-and-replace across the whole codebase.
///
/// Usage:
/// ```dart
/// Image.asset(AppAssets.APP_LOGO)
/// ```
class AppAssets {
  // ── Private constructor ───────────────────────────────────────────────────
  // Prevents this utility class from being accidentally instantiated.
  // It is a namespace of constants, not an object.
  AppAssets._();

  // ── General images ────────────────────────────────────────────────────────

  /// Full-screen background image shown during the native splash phase.
  static const String SPLASH_IMAGE = 'assets/app_images/splash_img.png';

  /// WanderStay brand logo referenced across multiple presentation.
  static const String APP_LOGO = 'assets/app_images/app_logo.png';

  // ── Onboarding slide images ───────────────────────────────────────────────

  /// Hero image for onboarding slide 1 — "Discover Amazing Places".
  static const String ONBOARDING_1 = 'assets/app_images/onboarding_first.png';

  /// Hero image for onboarding slide 2 — "Book with Ease".
  static const String ONBOARDING_2 = 'assets/app_images/onboarding_second.png';

  /// Hero image for onboarding slide 3 — "Travel Your Way".
  static const String ONBOARDING_3 = 'assets/app_images/onboarding_third.png';

  /// Google Logo for social login buttons.
  static const String GOOGLE_LOGO = 'assets/app_images/google_logo.png';

  /// Apple Logo for social login buttons.
  static const String APPLE_LOGO = 'assets/app_images/apple_logo.png';

  /// Location off logo for location permissions.
  static const String locationOff = 'assets/app_images/location_off.png';

  /// App logo for placeholders.
  static const String placeholder = 'assets/app_images/placeholder.png';
}
