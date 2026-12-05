/// Centralized image, icon, and illustration asset paths for WanderStay.
///
/// Kept separate from `AppConstants` per `CLAUDE.md` §3 so domain-specific
/// resource paths are isolated from scalar UI/math constants.
abstract final class AppAssets {
  /// Full-bleed Flutter splash artwork shown after the native launch screen.
  static const String splashImage =
      'assets/app_images/wanderstay_splash_img.png';

  /// Hero illustration for onboarding slide 1 (discover stays).
  static const String onboardingFirst =
      'assets/app_images/onboarding_image_1.jpeg';

  /// Hero illustration for onboarding slide 2 (plan stays and events).
  static const String onboardingSecond =
      'assets/app_images/onboarding_image_2.jpeg';

  /// Hero illustration for onboarding slide 3 (browse first, log in later).
  static const String onboardingThird =
      'assets/app_images/onboarding_image_3.jpeg';
}
