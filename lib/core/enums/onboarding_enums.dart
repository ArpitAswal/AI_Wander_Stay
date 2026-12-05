import 'package:wanderstay/core/localization/generated/app_localizations.dart';

/// Identifies each onboarding carousel page and maps it to its localization
/// keys and localized strings.
enum OnboardingSlideKey {
  /// Slide 1: discovering stays, villas, lofts, and event spaces.
  discover(
    titleKey: 'onboardingSlide1Title',
    descriptionKey: 'onboardingSlide1Description',
  ),

  /// Slide 2: filtering stays and event venues by capacity and amenities.
  events(
    titleKey: 'onboardingSlide2Title',
    descriptionKey: 'onboardingSlide2Description',
  ),

  /// Slide 3: browse-first experience before signing in to save or book.
  browseFreely(
    titleKey: 'onboardingSlide3Title',
    descriptionKey: 'onboardingSlide3Description',
  );

  const OnboardingSlideKey({
    required this.titleKey,
    required this.descriptionKey,
  });

  /// ARB localization key for this slide's heading.
  final String titleKey;

  /// ARB localization key for this slide's supporting description.
  final String descriptionKey;

  /// Resolves the localized heading from [l10n] for this slide.
  String title(AppLocalizations l10n) => switch (this) {
        OnboardingSlideKey.discover => l10n.onboardingSlide1Title,
        OnboardingSlideKey.events => l10n.onboardingSlide2Title,
        OnboardingSlideKey.browseFreely => l10n.onboardingSlide3Title,
      };

  /// Resolves the localized description from [l10n] for this slide.
  String description(AppLocalizations l10n) => switch (this) {
        OnboardingSlideKey.discover => l10n.onboardingSlide1Description,
        OnboardingSlideKey.events => l10n.onboardingSlide2Description,
        OnboardingSlideKey.browseFreely => l10n.onboardingSlide3Description,
      };
}
