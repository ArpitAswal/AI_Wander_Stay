/// Centralized image, icon, and illustration asset paths for WanderStay.
///
/// Kept separate from `AppConstants` per `CLAUDE.md` §3 so domain-specific
/// resource paths are isolated from scalar UI/math constants.
abstract final class AppAssets {
  /// Full-bleed Flutter splash artwork shown after the native launch screen.
  static const String splashImage =
      'assets/app_images/wanderstay_splash_img.png';

  /// WanderStay emblem mark used on auth and brand lockups.
  static const String appLogo = 'assets/app_images/wanderstay_app_logo.png';

  /// Multi-color Google mark displayed on social authentication buttons.
  static const String googleLogo = 'assets/app_images/google_logo.png';

  /// Monochrome Apple mark displayed on social authentication buttons.
  static const String appleLogo = 'assets/app_images/apple_logo.png';

  /// Hero illustration for onboarding slide 1 (discover stays).
  static const String onboardingFirst =
      'assets/app_images/onboarding_image_1.jpeg';

  /// Hero illustration for onboarding slide 2 (plan stays and events).
  static const String onboardingSecond =
      'assets/app_images/onboarding_image_2.jpeg';

  /// Hero illustration for onboarding slide 3 (browse first, log in later).
  static const String onboardingThird =
      'assets/app_images/onboarding_image_3.jpeg';

  /// Bundled Markdown file for WanderStay Terms of Service.
  static const String termsOfService = 'assets/legal/terms_of_service.md';

  /// Bundled Markdown file for WanderStay Privacy Policy.
  static const String privacyPolicy = 'assets/legal/privacy_policy.md';

  /// Hero illustration for sign-up screen.
  static const String signUpHero = 'assets/app_images/signUp_hero.png';

  /// Hero illustration for sign-in screen.
  static const String signInHero = 'assets/app_images/signIn_hero.png';

  /// Bundled placeholder image shown while network photos load or are empty.
  static const String placeholderImage = 'assets/app_images/placeholder.png';

  /// Custom delete-all action icon shown in the Wishlist header.
  static const String deleteWishlistLogo =
      'assets/app_images/wanderstay_delete_logo.png';

  /// Custom clear-cart action icon shown in the Cart header.
  static const String clearCartLogo =
      'assets/app_images/wanderstay_clear_cart.png';

  /// Custom destructive icon shown inside the Delete Account confirmation dialog.
  static const String deleteAccountIcon = 'assets/app_images/delete.png';

  /// Official UPI app logos for the payment method sheet.
  static const String upiGpayLogo = 'assets/app_images/gpay.png';
  static const String upiPhonePeLogo = 'assets/app_images/phonepe.png';
  static const String upiPaytmLogo = 'assets/app_images/paytm.png';
  static const String upiAmazonLogo = 'assets/app_images/amazon.png';
  static const String upiAxisLogo = 'assets/app_images/axis.png';
  static const String upiSbiLogo = 'assets/app_images/sbi.png';
}
