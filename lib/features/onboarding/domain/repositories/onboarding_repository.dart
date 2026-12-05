import 'package:wanderstay/features/onboarding/domain/entities/onboarding_page.dart';

/// Domain repository contract for onboarding slides and completion state.
abstract interface class OnboardingRepository {
  /// Returns the ordered list of onboarding slides to display.
  List<OnboardingPage> getPages();

  /// Synchronously reads whether the user has completed or skipped onboarding.
  bool isOnboardingCompleted();

  /// Persists that onboarding has been completed.
  Future<void> completeOnboarding();
}
