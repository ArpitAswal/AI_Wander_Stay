import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/enums/onboarding_enums.dart';
import 'package:wanderstay/features/onboarding/domain/entities/onboarding_page.dart';
import 'package:wanderstay/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:wanderstay/features/onboarding/presentation/viewmodels/onboarding_cubit.dart';
import 'package:wanderstay/features/onboarding/presentation/viewmodels/onboarding_state.dart';

class _MockOnboardingRepository extends Mock implements OnboardingRepository {}

void main() {
  late _MockOnboardingRepository mockRepository;

  const List<OnboardingPage> samplePages = <OnboardingPage>[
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

  setUp(() {
    mockRepository = _MockOnboardingRepository();
    when(() => mockRepository.getPages()).thenReturn(samplePages);
    when(() => mockRepository.completeOnboarding()).thenAnswer((_) async {});
  });

  group('OnboardingCubit', () {
    test('initial state starts at page 0 with all slides loaded', () {
      final OnboardingCubit cubit = OnboardingCubit(mockRepository);
      addTearDown(cubit.close);

      expect(
        cubit.state,
        const OnboardingState(pages: samplePages, currentPage: 0),
      );
      expect(cubit.state.isLastPage, isFalse);
    });

    blocTest<OnboardingCubit, OnboardingState>(
      'onPageChanged updates currentPage for valid indices and ignores invalid',
      build: () => OnboardingCubit(mockRepository),
      act: (OnboardingCubit cubit) {
        cubit.onPageChanged(-1);
        cubit.onPageChanged(99);
        cubit.onPageChanged(2);
      },
      expect: () => <OnboardingState>[
        const OnboardingState(pages: samplePages, currentPage: 2),
      ],
    );

    blocTest<OnboardingCubit, OnboardingState>(
      'nextOrComplete advances page until last slide then persists completion',
      build: () => OnboardingCubit(mockRepository),
      act: (OnboardingCubit cubit) async {
        await cubit.nextOrComplete();
        await cubit.nextOrComplete();
        await cubit.nextOrComplete();
      },
      expect: () => <OnboardingState>[
        const OnboardingState(pages: samplePages, currentPage: 1),
        const OnboardingState(pages: samplePages, currentPage: 2),
        const OnboardingState(
          pages: samplePages,
          currentPage: 2,
          isCompleting: true,
        ),
        const OnboardingState(
          pages: samplePages,
          currentPage: 2,
          isCompleting: false,
          isCompleted: true,
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.completeOnboarding()).called(1);
      },
    );

    blocTest<OnboardingCubit, OnboardingState>(
      'skip persists completion immediately from any page',
      build: () => OnboardingCubit(mockRepository),
      act: (OnboardingCubit cubit) => cubit.skip(),
      expect: () => <OnboardingState>[
        const OnboardingState(
          pages: samplePages,
          currentPage: 0,
          isCompleting: true,
        ),
        const OnboardingState(
          pages: samplePages,
          currentPage: 0,
          isCompleting: false,
          isCompleted: true,
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.completeOnboarding()).called(1);
      },
    );
  });
}
