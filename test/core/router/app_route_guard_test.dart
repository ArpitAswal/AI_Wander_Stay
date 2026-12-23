import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/router/app_route_guard.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockPreferencesService extends Mock implements PreferencesService {}

void main() {
  late _MockAuthRepository mockAuth;
  late _MockPreferencesService mockPrefs;
  late StreamController<AuthUser?> controller;

  const AuthUser unverifiedUser = AuthUser(
    uid: 'u1',
    email: 'a@b.com',
    displayName: 'A',
    emailVerified: false,
  );
  const AuthUser verifiedUser = AuthUser(
    uid: 'u1',
    email: 'a@b.com',
    displayName: 'A',
    emailVerified: true,
  );

  AppRouteGuard createGuard({AuthUser? user, bool onboardingDone = true}) {
    when(() => mockAuth.currentUser).thenReturn(user);
    when(() => mockPrefs.isOnboardingCompleted).thenReturn(onboardingDone);
    final SessionCubit cubit = SessionCubit(mockAuth, mockPrefs);
    addTearDown(cubit.close);
    return AppRouteGuard(preferencesService: mockPrefs, sessionCubit: cubit);
  }

  setUp(() {
    mockAuth = _MockAuthRepository();
    mockPrefs = _MockPreferencesService();
    controller = StreamController<AuthUser?>.broadcast();
    when(() => mockAuth.userChanges).thenAnswer((_) => controller.stream);
  });

  tearDown(() async {
    await controller.close();
  });

  group('AppRoutes.validateRedirectTarget', () {
    test('rejects external URLs, protocol-relative, and auth/verify loops', () {
      expect(AppRoutes.validateRedirectTarget('https://evil.com'), isNull);
      expect(AppRoutes.validateRedirectTarget('//evil.com'), isNull);
      expect(AppRoutes.validateRedirectTarget('/auth'), isNull);
      expect(AppRoutes.validateRedirectTarget('/auth/sign-in'), isNull);
      expect(AppRoutes.validateRedirectTarget('/verify-email'), isNull);
      expect(AppRoutes.validateRedirectTarget('/onboarding'), isNull);
      expect(AppRoutes.validateRedirectTarget('/unknown'), isNull);
    });

    test('accepts valid internal routes', () {
      expect(
        AppRoutes.validateRedirectTarget('/booking/summary'),
        '/booking/summary',
      );
      expect(AppRoutes.validateRedirectTarget('/explore'), '/explore');
      expect(
        AppRoutes.validateRedirectTarget('/explore/property/1'),
        '/explore/property/1',
      );
      expect(
        AppRoutes.validateRedirectTarget('/explore/section/featured'),
        '/explore/section/featured',
      );
      expect(
        AppRoutes.validateRedirectTarget('/explore/destinations'),
        '/explore/destinations',
      );
    });
  });

  group('AppRouteGuard', () {
    test('never redirects away from /splash', () {
      final AppRouteGuard guard = createGuard(onboardingDone: false);
      expect(
        guard.evaluate(
          matchedLocation: AppRoutes.splash,
          fullUri: Uri.parse('/splash'),
        ),
        isNull,
      );
    });

    test('Rule 1: / redirects to /onboarding when incomplete, else /explore',
        () {
      final AppRouteGuard incomplete = createGuard(onboardingDone: false);
      expect(
        incomplete.evaluate(
          matchedLocation: AppRoutes.root,
          fullUri: Uri.parse('/'),
        ),
        AppRoutes.onboarding,
      );

      final AppRouteGuard done = createGuard(onboardingDone: true);
      expect(
        done.evaluate(
          matchedLocation: AppRoutes.root,
          fullUri: Uri.parse('/'),
        ),
        AppRoutes.explore,
      );
    });

    test(
        'Rule 2: sign-up as unverified routes to /verify-email preserving from',
        () {
      final AppRouteGuard guard = createGuard(user: unverifiedUser);
      expect(
        guard.evaluate(
          matchedLocation: AppRoutes.signUp,
          fullUri: Uri.parse('/auth/sign-up?from=%2Fbooking%2Fsummary'),
        ),
        '/verify-email?from=%2Fbooking%2Fsummary',
      );
    });

    test(
        'Rule 2 + Rule 4 chain: unverified sign-in with protected from redirects to /verify-email',
        () {
      final AppRouteGuard guard = createGuard(user: unverifiedUser);
      expect(
        guard.evaluate(
          matchedLocation: AppRoutes.signIn,
          fullUri: Uri.parse('/auth/sign-in?from=%2Fbooking%2Fsummary'),
        ),
        '/verify-email?from=%2Fbooking%2Fsummary',
      );
      expect(
        guard.evaluate(
          matchedLocation: AppRoutes.signIn,
          fullUri: Uri.parse('/auth/sign-in'),
        ),
        AppRoutes.explore,
      );
    });

    test(
        'Rule 2: verified user on guest-only route goes to valid from or /explore',
        () {
      final AppRouteGuard guard = createGuard(user: verifiedUser);
      expect(
        guard.evaluate(
          matchedLocation: AppRoutes.auth,
          fullUri: Uri.parse('/auth?from=%2Fbooking%2Fsummary'),
        ),
        '/booking/summary',
      );
      expect(
        guard.evaluate(
          matchedLocation: AppRoutes.onboarding,
          fullUri: Uri.parse('/onboarding?from=https%3A%2F%2Fevil.com'),
        ),
        AppRoutes.explore,
      );
    });

    test('Rule 3: guest on /verify-email goes to /auth', () {
      final AppRouteGuard guard = createGuard(user: null);
      expect(
        guard.evaluate(
          matchedLocation: AppRoutes.verifyEmail,
          fullUri: Uri.parse('/verify-email?from=%2Fbooking%2Fsummary'),
        ),
        '/auth?from=%2Fbooking%2Fsummary',
      );
    });

    test(
        'Rule 3: guest on /verify-email redirects once to /auth/sign-up after unverified account discard',
        () async {
      when(() => mockAuth.currentUser).thenReturn(unverifiedUser);
      when(() => mockPrefs.isOnboardingCompleted).thenReturn(true);
      when(() => mockAuth.reloadUser()).thenAnswer((_) async => unverifiedUser);
      when(() => mockAuth.discardUnverifiedAccount()).thenAnswer((_) async {});
      when(() => mockPrefs.setRememberMe(any())).thenAnswer((_) async => true);
      when(() => mockPrefs.setRememberedEmail(any()))
          .thenAnswer((_) async => true);

      final SessionCubit cubit = SessionCubit(mockAuth, mockPrefs);
      addTearDown(cubit.close);
      final AppRouteGuard guard =
          AppRouteGuard(preferencesService: mockPrefs, sessionCubit: cubit);

      await cubit.discardUnverifiedAccount();

      // First Rule 3 evaluation consumes the one-shot discard redirect.
      expect(
        guard.evaluate(
          matchedLocation: AppRoutes.verifyEmail,
          fullUri: Uri.parse('/verify-email?from=%2Fbooking%2Fsummary'),
        ),
        '/auth/sign-up?from=%2Fbooking%2Fsummary',
      );
      // Subsequent Rule 3 evaluation falls back cleanly to /auth.
      expect(
        guard.evaluate(
          matchedLocation: AppRoutes.verifyEmail,
          fullUri: Uri.parse('/verify-email?from=%2Fbooking%2Fsummary'),
        ),
        '/auth?from=%2Fbooking%2Fsummary',
      );
    });

    test(
        'Rule 4: verified-only route redirects guest to /auth and unverified to /verify-email',
        () {
      final AppRouteGuard guestGuard = createGuard(user: null);
      expect(
        guestGuard.evaluate(
          matchedLocation: AppRoutes.bookingSummary,
          fullUri: Uri.parse('/booking/summary'),
        ),
        '/auth?from=%2Fbooking%2Fsummary',
      );

      final AppRouteGuard unverifiedGuard = createGuard(user: unverifiedUser);
      expect(
        unverifiedGuard.evaluate(
          matchedLocation: AppRoutes.bookingSummary,
          fullUri: Uri.parse('/booking/summary'),
        ),
        '/verify-email?from=%2Fbooking%2Fsummary',
      );

      final AppRouteGuard verifiedGuard = createGuard(user: verifiedUser);
      expect(
        verifiedGuard.evaluate(
          matchedLocation: AppRoutes.bookingSummary,
          fullUri: Uri.parse('/booking/summary'),
        ),
        isNull,
      );
    });

    test(
        'Rule 5: verified user on /verify-email goes to valid from or /explore',
        () {
      final AppRouteGuard guard = createGuard(user: verifiedUser);
      expect(
        guard.evaluate(
          matchedLocation: AppRoutes.verifyEmail,
          fullUri: Uri.parse('/verify-email?from=%2Fbooking%2Fsummary'),
        ),
        '/booking/summary',
      );
      expect(
        guard.evaluate(
          matchedLocation: AppRoutes.verifyEmail,
          fullUri: Uri.parse('/verify-email'),
        ),
        AppRoutes.explore,
      );
    });
  });
}
