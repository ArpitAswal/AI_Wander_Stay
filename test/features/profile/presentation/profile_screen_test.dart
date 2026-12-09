import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_navigator.dart';
import 'package:wanderstay/core/router/app_router.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/go_router_app_navigator.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockPreferencesService extends Mock implements PreferencesService {}

void main() {
  late _MockAuthRepository mockAuth;
  late _MockPreferencesService mockPrefs;
  late StreamController<AuthUser?> userController;
  late SessionCubit sessionCubit;
  late GoRouter router;
  late int cleanupHookCalls;

  const AuthUser verifiedUser = AuthUser(
    uid: 'u1',
    email: 'alex@example.com',
    displayName: 'Alex Morgan',
    emailVerified: true,
  );

  Future<void> initRouter({
    AuthUser? user,
    Future<void> Function()? onSignOutCleanup,
  }) async {
    await Injection.getIt.reset();
    cleanupHookCalls = 0;
    mockAuth = _MockAuthRepository();
    mockPrefs = _MockPreferencesService();
    userController = StreamController<AuthUser?>.broadcast();

    when(() => mockAuth.userChanges).thenAnswer((_) => userController.stream);
    when(() => mockAuth.currentUser).thenReturn(user);
    when(() => mockAuth.signOut()).thenAnswer((_) async {});
    when(() => mockPrefs.isOnboardingCompleted).thenReturn(true);

    sessionCubit = SessionCubit(
      mockAuth,
      mockPrefs,
      onSignOutCleanup: onSignOutCleanup ??
          () async {
            cleanupHookCalls++;
          },
    );

    router = AppRouter.create(
      preferencesService: mockPrefs,
      sessionCubit: sessionCubit,
      initialLocation: AppRoutes.profile,
    );

    Injection.getIt.registerSingleton<PreferencesService>(mockPrefs);
    Injection.getIt.registerSingleton<AuthRepository>(mockAuth);
    Injection.getIt.registerSingleton<SessionCubit>(sessionCubit);
    Injection.getIt.registerSingleton<GoRouter>(router);
    Injection.getIt.registerSingleton<AppNavigator>(
      GoRouterAppNavigator(router),
    );
  }

  tearDown(() async {
    router.dispose();
    await sessionCubit.close();
    await userController.close();
    await Injection.getIt.reset();
  });

  Widget buildSubject({
    Size size = const Size(390, 844),
  }) {
    return MediaQuery(
      data: MediaQueryData(size: size, disableAnimations: true),
      child: MaterialApp.router(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalization.localizationsDelegates,
        supportedLocales: AppLocalization.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  group('ProfileScreen SignOut flow', () {
    testWidgets(
      'hides Sign out and shows primary Log in button for guest sessions that opens AuthScreen',
      (WidgetTester tester) async {
        await initRouter(user: null);

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        expect(find.text('Sign out'), findsNothing);
        final Finder logInButton =
            find.widgetWithText(ElevatedButton, 'Log in');
        expect(logInButton, findsOneWidget);

        await tester.tap(logInButton);
        await tester.pumpAndSettle();

        expect(
          router
              .routerDelegate.currentConfiguration.matches.last.matchedLocation,
          AppRoutes.auth,
        );
        expect(find.text('Get started'), findsOneWidget);
      },
    );

    testWidgets(
      'shows centered width-constrained Sign out on tablet beside rail, cancels cleanly, and signs out to Explore on confirm',
      (WidgetTester tester) async {
        await initRouter(user: verifiedUser);
        tester.view.physicalSize = const Size(1100, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildSubject(size: const Size(1100, 800)));
        await tester.pumpAndSettle();

        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.widgetWithText(ElevatedButton, 'Sign out'), findsOneWidget);

        // Constrained button width on tablet (< full width minus rail).
        final Size buttonSize = tester.getSize(
          find.widgetWithText(ElevatedButton, 'Sign out'),
        );
        expect(buttonSize.width, lessThanOrEqualTo(460.0));

        // Tap Sign out -> Cancel keeps user signed in on Profile.
        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign out'));
        await tester.pumpAndSettle();
        expect(find.text('Sign out of WanderStay?'), findsOneWidget);
        expect(find.text('You can log back in at any time.'), findsOneWidget);
        await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
        await tester.pumpAndSettle();
        verifyNever(() => mockAuth.signOut());
        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.profile,
        );

        // Tap Sign out -> Confirm pops dialog, runs cleanup + signOut, and goes to Explore.
        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign out'));
        await tester.pumpAndSettle();
        final ModalRoute<dynamic>? dialogRoute = ModalRoute.of(
          tester.element(find.text('Sign out of WanderStay?')),
        );
        expect(
          dialogRoute?.settings.name,
          AppRouteNames.signOutConfirmDialog,
        );

        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign out').last);
        await tester.pumpAndSettle();

        verify(() => mockAuth.signOut()).called(1);
        verifyNever(() => mockPrefs.setOnboardingCompleted(any()));
        expect(cleanupHookCalls, 1);
        expect(sessionCubit.state.isGuest, isTrue);
        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.explore,
        );
      },
    );

    testWidgets(
      'stays on Profile and shows error message when signOut fails',
      (WidgetTester tester) async {
        await initRouter(user: verifiedUser);
        when(() => mockAuth.signOut()).thenThrow(Exception('boom'));

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign out'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign out').last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text("Couldn't sign out. Try again."), findsOneWidget);
        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.profile,
        );
        expect(sessionCubit.state.isVerified, isTrue);

        // Allow StatusMessage auto-dismiss timer to settle cleanly.
        await tester.pumpAndSettle(const Duration(seconds: 5));
      },
    );
  });
}
