import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:wanderstay/core/storage/secure_storage_service.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/email_verification_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_cubit.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockPreferencesService extends Mock implements PreferencesService {}

class _MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  late _MockAuthRepository mockAuth;
  late _MockPreferencesService mockPrefs;
  late _MockSecureStorageService mockSecureStorage;
  late StreamController<AuthUser?> userController;
  late SessionCubit sessionCubit;
  late GoRouter router;
  late DateTime currentTime;

  const AuthUser unverifiedUser = AuthUser(
    uid: 'uid-1',
    email: 'alex@example.com',
    displayName: 'Alex Morgan',
    emailVerified: false,
  );
  const AuthUser verifiedUser = AuthUser(
    uid: 'uid-1',
    email: 'alex@example.com',
    displayName: 'Alex Morgan',
    emailVerified: true,
  );

  Future<void> initRouter({
    String initialLocation = AppRoutes.verifyEmail,
    DateTime? lastSentAt,
  }) async {
    await Injection.getIt.reset();
    currentTime = DateTime(2026, 12, 9, 10, 0, 0);
    mockAuth = _MockAuthRepository();
    mockPrefs = _MockPreferencesService();
    mockSecureStorage = _MockSecureStorageService();
    userController = StreamController<AuthUser?>.broadcast();

    when(() => mockAuth.userChanges).thenAnswer((_) => userController.stream);
    when(() => mockAuth.currentUser).thenReturn(unverifiedUser);
    when(() => mockAuth.lastVerificationSentAt).thenReturn(lastSentAt);
    when(() => mockAuth.pendingLink).thenReturn(null);
    when(() => mockAuth.cancelPendingLink()).thenReturn(null);
    when(() => mockAuth.consumeLastLinkWarning()).thenReturn(null);
    when(() => mockAuth.setLanguageCode(any())).thenAnswer((_) async {});
    when(() => mockAuth.signOut()).thenAnswer((_) async {});
    when(() => mockPrefs.isOnboardingCompleted).thenReturn(true);
    when(() => mockPrefs.setRememberMe(any())).thenAnswer((_) async => true);
    when(() => mockPrefs.setRememberedEmail(any()))
        .thenAnswer((_) async => true);
    when(() => mockSecureStorage.writeRememberedPassword(any()))
        .thenAnswer((_) async {});

    sessionCubit = SessionCubit(
      mockAuth,
      mockPrefs,
      secureStorageService: mockSecureStorage,
    );

    router = AppRouter.create(
      preferencesService: mockPrefs,
      sessionCubit: sessionCubit,
      initialLocation: initialLocation,
    );

    Injection.getIt.registerSingleton<PreferencesService>(mockPrefs);
    Injection.getIt.registerSingleton<SecureStorageService>(mockSecureStorage);
    Injection.getIt.registerSingleton<AuthRepository>(mockAuth);
    Injection.getIt.registerSingleton<SessionCubit>(sessionCubit);
    Injection.getIt.registerFactory<SignInCubit>(
      () => SignInCubit(mockAuth, sessionCubit),
    );
    Injection.getIt.registerFactory<SignUpCubit>(
      () => SignUpCubit(mockAuth, sessionCubit),
    );
    Injection.getIt.registerFactory<SocialAuthCubit>(
      () => SocialAuthCubit(mockAuth, sessionCubit),
    );
    Injection.getIt.registerFactory<EmailVerificationCubit>(
      () => EmailVerificationCubit(
        mockAuth,
        sessionCubit,
        now: () => currentTime,
      ),
    );
    Injection.getIt.registerSingleton<GoRouter>(router);
    Injection.getIt.registerSingleton<AppNavigator>(
      GoRouterAppNavigator(router),
    );
  }

  tearDown(() async {
    rootBundle.clear();
    router.dispose();
    await sessionCubit.close();
    await userController.close();
    await Injection.getIt.reset();
  });

  Widget buildSubject({Size size = const Size(390, 844)}) {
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

  group('EmailVerificationScreen', () {
    testWidgets(
      'renders centered content with no back button, shows booking chip with from param, and keeps tablet single column',
      (WidgetTester tester) async {
        await initRouter(
          initialLocation: '${AppRoutes.verifyEmail}?from=%2Fbooking%2Fsummary',
        );

        // Tablet landscape size: stays centered single column (no split layout).
        tester.view.physicalSize = const Size(1100, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildSubject(size: const Size(1100, 800)));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.arrow_back), findsNothing);
        expect(find.text('Verify your email'), findsOneWidget);
        expect(find.text('alex@example.com'), findsOneWidget);
        expect(find.text('Verify to continue booking'), findsOneWidget);
        expect(find.text("I've verified"), findsOneWidget);
        expect(find.text('Resend email'), findsOneWidget);
        expect(find.text("Can't find it? Check spam."), findsOneWidget);
        expect(find.text('Continue browsing'), findsOneWidget);
        expect(find.text('Use a different email'), findsOneWidget);
      },
    );

    testWidgets(
      'shows cooldown timer and prominent spam hint when 3 minutes elapsed',
      (WidgetTester tester) async {
        await initRouter(
          lastSentAt: DateTime(2026, 12, 9, 9, 59, 42),
        );

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        expect(find.text('Resend email (0:42)'), findsOneWidget);
        final OutlinedButton resendButton = tester.widget(
          find.widgetWithText(OutlinedButton, 'Resend email (0:42)'),
        );
        expect(resendButton.onPressed, isNull);

        // Simulate background resume after 3 minutes.
        currentTime = currentTime.add(const Duration(minutes: 3));
        when(() => mockAuth.reloadUser())
            .thenAnswer((_) async => unverifiedUser);
        tester.binding
            .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();

        expect(
          find.text(
            "Didn't get it? Check your spam folder, or use a different email.",
          ),
          findsOneWidget,
        );
        expect(find.text('Resend email'), findsOneWidget);
      },
    );

    testWidgets(
      'shows LoadingOverlay and not-verified notice on manual check, then redirects when verified',
      (WidgetTester tester) async {
        await initRouter();

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final Completer<AuthUser?> completer = Completer<AuthUser?>();
        when(() => mockAuth.reloadUser()).thenAnswer((_) => completer.future);

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        await tester.tap(find.text("I've verified"));
        await tester.pump();
        await tester.pump();

        expect(find.text('Checking verification...'), findsOneWidget);

        completer.complete(unverifiedUser);
        await tester.pumpAndSettle();

        expect(find.text('Checking verification...'), findsNothing);
        expect(
          find.text('Not verified yet. Open the link in the email.'),
          findsOneWidget,
        );

        when(() => mockAuth.reloadUser()).thenAnswer((_) async => verifiedUser);
        await tester.tap(find.text("I've verified"));
        await tester.pumpAndSettle();

        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.explore,
        );
      },
    );

    testWidgets(
      'Continue browsing routes to Explore cleanly',
      (WidgetTester tester) async {
        await initRouter();

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Continue browsing'));
        await tester.tap(find.text('Continue browsing'));
        await tester.pumpAndSettle();

        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.explore,
        );
      },
    );

    testWidgets(
      'Use a different email confirms permanent delete, discards account, and opens SignUp preserving from',
      (WidgetTester tester) async {
        await initRouter(
          initialLocation: '${AppRoutes.verifyEmail}?from=%2Fexplore%2F42',
        );

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        when(() => mockAuth.reloadUser())
            .thenAnswer((_) async => unverifiedUser);
        when(() => mockAuth.discardUnverifiedAccount())
            .thenAnswer((_) async {});

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Use a different email'));
        await tester.tap(find.text('Use a different email'));
        await tester.pumpAndSettle();

        expect(find.text('Use a different email?'), findsOneWidget);
        expect(
          find.text(
            'This removes the account for alex@example.com. You can then sign up again with a different email.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Remove & sign up'));
        await tester.pumpAndSettle();

        verify(() => mockAuth.discardUnverifiedAccount()).called(1);
        final Uri currentUri = router.routeInformationProvider.value.uri;
        expect(currentUri.path, AppRoutes.signUp);
        expect(currentUri.queryParameters['from'], '/explore/42');

        // Tapping Back on SignUpScreen after discard preserves `from` on AuthScreen.
        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();
        final Uri backUri = router.routeInformationProvider.value.uri;
        expect(backUri.path, AppRoutes.auth);
        expect(backUri.queryParameters['from'], '/explore/42');
      },
    );

    testWidgets(
      'discard falls back to signOut when Firebase requires recent login',
      (WidgetTester tester) async {
        await initRouter();

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        when(() => mockAuth.reloadUser())
            .thenAnswer((_) async => unverifiedUser);
        when(() => mockAuth.discardUnverifiedAccount())
            .thenThrow(const RequiresRecentLoginAuthException());

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Use a different email'));
        await tester.tap(find.text('Use a different email'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Remove & sign up'));
        await tester.pumpAndSettle();

        verify(() => mockAuth.signOut()).called(1);
        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.signUp,
        );
      },
    );
  });
}
