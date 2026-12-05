import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/enums/onboarding_enums.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/onboarding/domain/entities/onboarding_page.dart';
import 'package:wanderstay/features/onboarding/domain/repositories/onboarding_repository.dart';

/// [OnboardingRepository] implementation backed directly by [PreferencesService].
final class OnboardingRepositoryImpl implements OnboardingRepository {
  /// Creates an [OnboardingRepositoryImpl] using [_preferencesService].
  const OnboardingRepositoryImpl(this._preferencesService);

  final PreferencesService _preferencesService;

  static const List<OnboardingPage> _pages = <OnboardingPage>[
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
  ];

  @override
  List<OnboardingPage> getPages() => _pages;

  @override
  bool isOnboardingCompleted() => _preferencesService.isOnboardingCompleted;

  @override
  Future<void> completeOnboarding() =>
      _preferencesService.setOnboardingCompleted(true);
}
