import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/enums/onboarding_enums.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:wanderstay/features/onboarding/domain/entities/onboarding_page.dart';

class _MockPreferencesService extends Mock implements PreferencesService {}

void main() {
  late _MockPreferencesService mockPreferences;
  late OnboardingRepositoryImpl repository;

  setUp(() {
    mockPreferences = _MockPreferencesService();
    repository = OnboardingRepositoryImpl(mockPreferences);
  });

  group('OnboardingRepositoryImpl', () {
    test('getPages returns all 3 onboarding slides in order', () {
      final List<OnboardingPage> pages = repository.getPages();

      expect(pages, const <OnboardingPage>[
        OnboardingPage(
          slideKey: OnboardingSlideKey.discover,
          imageAsset: AppAssets.onboardingFirst,
        ),
        OnboardingPage(
          slideKey: OnboardingSlideKey.events,
          imageAsset: AppAssets.onboardingSecond,
        ),
        OnboardingPage(
          slideKey: OnboardingSlideKey.browseFreely,
          imageAsset: AppAssets.onboardingThird,
        ),
      ]);
    });

    test('isOnboardingCompleted delegates to PreferencesService', () {
      when(() => mockPreferences.isOnboardingCompleted).thenReturn(true);

      expect(repository.isOnboardingCompleted(), isTrue);
      verify(() => mockPreferences.isOnboardingCompleted).called(1);
    });

    test('completeOnboarding persists true via PreferencesService', () async {
      when(() => mockPreferences.setOnboardingCompleted(true))
          .thenAnswer((_) async => true);

      await repository.completeOnboarding();

      verify(() => mockPreferences.setOnboardingCompleted(true)).called(1);
    });
  });
}
