/// Centralized image, icon, and illustration asset paths for WanderStay.
///
/// Kept separate from `AppConstants` per `CLAUDE.md` §3 so domain-specific
/// resource paths are isolated from scalar UI/math constants.
abstract final class AppAssets {
  /// Full-bleed Flutter splash artwork shown after the native launch screen.
  static const String splashImage =
      'assets/app_images/wanderstay_splash_img.png';
}
