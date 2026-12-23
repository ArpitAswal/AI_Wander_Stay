import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_deep_link.dart';
import 'package:wanderstay/core/router/app_router.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/deep_link_coordinator.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockPreferencesService extends Mock implements PreferencesService {}

void main() {
  group('AppDeepLink', () {
    test('buildStayShareUri creates canonical HTTPS link with trip context',
        () {
      final Uri uri = AppDeepLink.buildStayShareUri(
        stayId: '191605',
        arrivalDate: DateTime(2026, 12, 20),
        departureDate: DateTime(2026, 12, 23),
        adults: 2,
        roomQty: 3,
        category: StayCategory.villas,
      );

      expect(
        uri.toString(),
        'https://moderate-firebase-projects.web.app/explore/listing/191605'
        '?arrival=2026-12-20&departure=2026-12-23&adults=2&rooms=3&category=villas',
      );
    });

    test('buildStayShareUri omits default adults/rooms/all category', () {
      final Uri uri = AppDeepLink.buildStayShareUri(
        stayId: '191605',
        adults: 1,
        roomQty: 1,
        category: StayCategory.all,
      );

      expect(
        uri.toString(),
        'https://moderate-firebase-projects.web.app/explore/listing/191605',
      );
    });

    test('normalizeIncomingUri maps HTTPS and custom schemes to internal paths',
        () {
      expect(
        AppDeepLink.normalizeIncomingUri(
          Uri.parse(
            'https://moderate-firebase-projects.web.app/explore/listing/191605?rooms=2',
          ),
        ).toString(),
        '/explore/listing/191605?rooms=2',
      );
      expect(
        AppDeepLink.normalizeIncomingUri(
          Uri.parse('wanderstay://open/explore/listing/191605?adults=3'),
        ).toString(),
        '/explore/listing/191605?adults=3',
      );
      expect(
        AppDeepLink.normalizeIncomingUri(
          Uri.parse('wanderstay://explore/listing/191605'),
        ).toString(),
        '/explore/listing/191605',
      );
    });

    test('parseStayUri extracts and clamps stay detail parameters safely', () {
      final StayDeepLinkParams? params = AppDeepLink.parseStayUri(
        Uri.parse(
          'https://moderate-firebase-projects.web.app/explore/listing/191605'
          '?arrival=2026-12-20&departure=2026-12-23&adults=99&rooms=0&category=hotels',
        ),
      );

      expect(params, isNotNull);
      expect(params!.stayId, '191605');
      expect(params.arrivalDate, DateTime(2026, 12, 20));
      expect(params.departureDate, DateTime(2026, 12, 23));
      expect(params.adults, 16);
      expect(params.roomQty, 1);
      expect(params.category, StayCategory.hotels);
    });
  });

  group('DeepLinkCoordinator', () {
    test('captures valid pre-splash deep links and ignores root/splash', () {
      final DeepLinkCoordinator coordinator = DeepLinkCoordinator();

      coordinator.captureIfPending(Uri.parse('/'));
      coordinator.captureIfPending(Uri.parse('/splash'));
      expect(coordinator.pendingUri, isNull);

      coordinator.captureIfPending(
        Uri.parse(
          'https://moderate-firebase-projects.web.app/explore/listing/191605?rooms=2',
        ),
      );
      expect(
        coordinator.pendingUri?.toString(),
        '/explore/listing/191605?rooms=2',
      );
      expect(
        coordinator.consumePendingUri()?.toString(),
        '/explore/listing/191605?rooms=2',
      );
      expect(coordinator.consumePendingUri(), isNull);

      coordinator.markSplashCompleted();
      coordinator.captureIfPending(Uri.parse('/explore/listing/999'));
      expect(coordinator.pendingUri, isNull);
    });

    testWidgets(
        'AppRouter defers pre-splash deep link even when onboarding incomplete',
        (WidgetTester tester) async {
      final _MockAuthRepository mockAuth = _MockAuthRepository();
      final _MockPreferencesService mockPrefs = _MockPreferencesService();
      final StreamController<AuthUser?> authStream =
          StreamController<AuthUser?>.broadcast();
      when(() => mockAuth.currentUser).thenReturn(null);
      when(() => mockAuth.userChanges).thenAnswer((_) => authStream.stream);
      when(() => mockPrefs.isOnboardingCompleted).thenReturn(false);

      final SessionCubit session = SessionCubit(mockAuth, mockPrefs);
      final DeepLinkCoordinator coordinator = DeepLinkCoordinator();
      final GoRouter router = AppRouter.create(
        preferencesService: mockPrefs,
        sessionCubit: session,
        deepLinkCoordinator: coordinator,
        initialLocation: AppRoutes.splash,
      );

      addTearDown(() async {
        router.dispose();
        await session.close();
        await authStream.close();
      });

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalization.localizationsDelegates,
          supportedLocales: AppLocalization.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pump();

      router.go(
        'https://moderate-firebase-projects.web.app/explore/listing/191605?rooms=2',
      );
      await tester.pump();

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.splash,
      );
      expect(
        coordinator.consumePendingUri()?.toString(),
        '/explore/listing/191605?rooms=2',
      );

      // Unmount SplashScreen so its 2s navigation timer is cancelled cleanly.
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
