import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/enums/onboarding_enums.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/features/onboarding/domain/entities/onboarding_page.dart';
import 'package:wanderstay/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:wanderstay/features/onboarding/presentation/viewmodels/onboarding_cubit.dart';
import 'package:wanderstay/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:wanderstay/features/onboarding/presentation/widgets/onboarding_controls.dart';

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

  Widget buildSubject({
    Size size = const Size(390, 844),
    bool disableAnimations = false,
  }) {
    return MediaQuery(
      data: MediaQueryData(
        size: size,
        disableAnimations: disableAnimations,
      ),
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalization.localizationsDelegates,
        supportedLocales: AppLocalization.supportedLocales,
        home: BlocProvider<OnboardingCubit>(
          create: (_) => OnboardingCubit(mockRepository),
          child: const OnboardingView(),
        ),
      ),
    );
  }

  group('OnboardingView adaptive & interactive behavior', () {
    testWidgets(
      'phone portrait renders slide 1, advances via Next, hides Skip on last page, and completes',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildSubject(size: const Size(390, 844)));
        await tester.pumpAndSettle();

        expect(find.text('Find stays that fit the trip'), findsOneWidget);
        expect(find.text('Skip'), findsOneWidget);
        expect(find.text('Next'), findsOneWidget);
        expect(find.bySemanticsLabel('Page 1 of 3'), findsOneWidget);

        // Verify Skip meets minimum 48dp hit target.
        final Size skipSize = tester.getSize(find.byType(TextButton));
        expect(skipSize.height, greaterThanOrEqualTo(48.0));

        // Verify Primary button spans available width.
        final double buttonWidth =
            tester.getSize(find.byType(ElevatedButton)).width;
        expect(buttonWidth, greaterThan(300.0));

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('Plan stays and events'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('Browse first, log in later'), findsOneWidget);
        expect(find.text('Get started'), findsOneWidget);

        // Skip button is hidden on last page.
        final OnboardingSkipButton skipWidget = tester
            .widget<OnboardingSkipButton>(find.byType(OnboardingSkipButton));
        expect(skipWidget.visible, isFalse);

        await tester.tap(find.text('Get started'));
        await tester.pumpAndSettle();
        verify(() => mockRepository.completeOnboarding()).called(1);
      },
    );

    testWidgets('tablet portrait renders cleanly without overflow', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildSubject(size: const Size(768, 1024)));
      await tester.pumpAndSettle();

      expect(find.text('Find stays that fit the trip'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tablet landscape renders split layout without overflow', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1100, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildSubject(size: const Size(1100, 800)));
      await tester.pumpAndSettle();

      expect(find.text('Find stays that fit the trip'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('short landscape window renders compact split layout safely', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 480);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildSubject(size: const Size(800, 480)));
      await tester.pumpAndSettle();

      expect(find.text('Find stays that fit the trip'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reduced motion jumps cleanly between pages', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildSubject(size: const Size(390, 844), disableAnimations: true),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next'));
      await tester.pump();

      expect(find.text('Plan stays and events'), findsOneWidget);
    });
  });
}
