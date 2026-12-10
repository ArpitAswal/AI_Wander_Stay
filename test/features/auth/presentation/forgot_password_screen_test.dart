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
import 'package:wanderstay/features/auth/presentation/viewmodels/forgot_password_cubit.dart';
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
  DateTime? repoResetSentAt;

  Future<void> initRouter({
    String initialLocation = AppRoutes.signIn,
  }) async {
    await Injection.getIt.reset();
    currentTime = DateTime(2026, 12, 9, 11, 30, 0);
    repoResetSentAt = null;
    mockAuth = _MockAuthRepository();
    mockPrefs = _MockPreferencesService();
    mockSecureStorage = _MockSecureStorageService();
    userController = StreamController<AuthUser?>.broadcast();

    when(() => mockAuth.userChanges).thenAnswer((_) => userController.stream);
    when(() => mockAuth.currentUser).thenReturn(null);
    when(() => mockAuth.lastVerificationSentAt).thenReturn(null);
    when(() => mockAuth.lastPasswordResetSentAt)
        .thenAnswer((_) => repoResetSentAt);
    when(() => mockAuth.pendingLink).thenReturn(null);
    when(() => mockAuth.cancelPendingLink()).thenReturn(null);
    when(() => mockAuth.consumeLastLinkWarning()).thenReturn(null);
    when(() => mockAuth.setLanguageCode(any())).thenAnswer((_) async {});
    when(() => mockPrefs.isOnboardingCompleted).thenReturn(true);
    when(() => mockPrefs.rememberMe).thenReturn(false);
    when(() => mockPrefs.rememberedEmail).thenReturn(null);
    when(() => mockSecureStorage.readRememberedPassword())
        .thenAnswer((_) async => null);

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
      () => SignInCubit(
        mockAuth,
        sessionCubit,
        preferencesService: mockPrefs,
        secureStorageService: mockSecureStorage,
      ),
    );
    Injection.getIt.registerFactory<SignUpCubit>(
      () => SignUpCubit(mockAuth, sessionCubit),
    );
    Injection.getIt.registerFactory<SocialAuthCubit>(
      () => SocialAuthCubit(mockAuth, sessionCubit),
    );
    Injection.getIt.registerFactory<EmailVerificationCubit>(
      () => EmailVerificationCubit(mockAuth, sessionCubit),
    );
    Injection.getIt.registerFactory<ForgotPasswordCubit>(
      () => ForgotPasswordCubit(mockAuth, now: () => currentTime),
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

  Finder fieldByLabel(String label) => find.ancestor(
        of: find.text(label),
        matching: find.byType(TextFormField),
      );

  EditableText editableFor(WidgetTester tester, String label) => tester.widget(
        find.descendant(
          of: fieldByLabel(label),
          matching: find.byType(EditableText),
        ),
      );

  group('ForgotPasswordScreen', () {
    testWidgets(
      'navigates from SignIn with typed email payload, validates locally, shows LoadingOverlay, and transitions to sent view',
      (WidgetTester tester) async {
        await initRouter(initialLocation: AppRoutes.signIn);

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final Completer<void> completer = Completer<void>();
        when(() => mockAuth.sendPasswordResetEmail('alex@example.com'))
            .thenAnswer((_) {
          repoResetSentAt = currentTime;
          return completer.future;
        });

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        await tester.enterText(fieldByLabel('Email'), '  alex@example.com  ');
        await tester.tap(find.text('Forgot password?'));
        await tester.pumpAndSettle();

        expect(
          router
              .routerDelegate.currentConfiguration.matches.last.matchedLocation,
          AppRoutes.forgotPassword,
        );
        expect(find.text('Reset your password'), findsOneWidget);
        // Prefilled from SignIn payload without auto-submitting.
        expect(
            editableFor(tester, 'Email').controller.text, 'alex@example.com');
        verifyNever(() => mockAuth.sendPasswordResetEmail(any()));

        await tester
            .tap(find.widgetWithText(ElevatedButton, 'Send reset link'));
        await tester.pump();
        await tester.pump();

        expect(find.text('Sending reset link...'), findsOneWidget);

        completer.complete();
        await tester.pumpAndSettle();

        expect(find.text('Sending reset link...'), findsNothing);
        expect(find.text('Check your email'), findsOneWidget);
        expect(find.textContaining('alex@example.com', findRichText: true),
            findsOneWidget);
        expect(find.text('Resend email (1:00)'), findsOneWidget);
      },
    );

    testWidgets(
      'keeps cooldown active across Try a different email AND re-entry, and allows resend + pop back to Sign In',
      (WidgetTester tester) async {
        await initRouter(initialLocation: AppRoutes.signIn);

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        when(() => mockAuth.sendPasswordResetEmail('alex@example.com'))
            .thenAnswer((_) async {
          repoResetSentAt = currentTime;
        });

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        await tester.enterText(fieldByLabel('Email'), 'alex@example.com');
        await tester.tap(find.text('Forgot password?'));
        await tester.pumpAndSettle();

        await tester
            .tap(find.widgetWithText(ElevatedButton, 'Send reset link'));
        await tester.pumpAndSettle();
        expect(find.text('Resend email (1:00)'), findsOneWidget);
        expect(find.text("Can't find it? Check spam."), findsOneWidget);

        // Enter a different email clears/focuses field while keeping cooldown in place.
        await tester.tap(find.text('Enter a different email'));
        await tester.pumpAndSettle();
        expect(editableFor(tester, 'Email').controller.text, isEmpty);
        final ElevatedButton disabledSend = tester.widget(
          find.widgetWithText(ElevatedButton, 'Send reset link (1:00)'),
        );
        expect(disabledSend.onPressed, isNull);

        // Leaving via back arrow and returning after 18s preserves 0:42 cooldown!
        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();
        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.signIn,
        );

        currentTime = currentTime.add(const Duration(seconds: 18));
        await tester.tap(find.text('Forgot password?'));
        await tester.pumpAndSettle();
        expect(find.text('Send reset link (0:42)'), findsOneWidget);

        // Once 60s elapses, user can send & then tap Back to log in.
        currentTime = currentTime.add(const Duration(seconds: 42));
        tester.binding
            .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();
        expect(find.text('Send reset link'), findsOneWidget);

        await tester
            .tap(find.widgetWithText(ElevatedButton, 'Send reset link'));
        await tester.pumpAndSettle();
        expect(find.text('Check your email'), findsOneWidget);

        await tester.ensureVisible(find.text('Back to log in'));
        await tester.tap(find.text('Back to log in'));
        await tester.pumpAndSettle();
        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.signIn,
        );
      },
    );

    testWidgets(
      'shows retryable banner on NetworkAuthException and retries submission',
      (WidgetTester tester) async {
        await initRouter(initialLocation: AppRoutes.forgotPassword);

        tester.view.physicalSize = const Size(1100, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        int calls = 0;
        when(() => mockAuth.sendPasswordResetEmail('alex@example.com'))
            .thenAnswer((_) async {
          calls++;
          if (calls == 1) {
            throw const NetworkAuthException();
          }
          repoResetSentAt = currentTime;
        });

        await tester.pumpWidget(buildSubject(size: const Size(1100, 800)));
        await tester.pumpAndSettle();

        // Tablet landscape keeps single-column centered layout (no split tagline).
        expect(find.text('Pick up right where you left off.'), findsNothing);

        await tester.enterText(fieldByLabel('Email'), 'alex@example.com');
        await tester
            .tap(find.widgetWithText(ElevatedButton, 'Send reset link'));
        await tester.pumpAndSettle();

        expect(
          find.text('No connection. Check your network and try again.'),
          findsOneWidget,
        );
        await tester.tap(find.widgetWithText(TextButton, 'Retry'));
        await tester.pumpAndSettle();

        expect(find.text('Check your email'), findsOneWidget);
        expect(find.text('Reset link sent. Check your email.'), findsOneWidget);
        verify(() => mockAuth.sendPasswordResetEmail('alex@example.com'))
            .called(2);
        await tester.pumpAndSettle(const Duration(seconds: 3));
      },
    );

    testWidgets(
      'does not emit Email sent toast when a follow-up resend fails',
      (WidgetTester tester) async {
        await initRouter(initialLocation: AppRoutes.forgotPassword);

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        int calls = 0;
        when(() => mockAuth.sendPasswordResetEmail('alex@example.com'))
            .thenAnswer((_) async {
          calls++;
          if (calls == 3) {
            throw const NetworkAuthException();
          }
          repoResetSentAt = currentTime;
        });

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        await tester.enterText(fieldByLabel('Email'), 'alex@example.com');
        await tester
            .tap(find.widgetWithText(ElevatedButton, 'Send reset link'));
        await tester.pumpAndSettle(const Duration(seconds: 3));

        // 1st resend succeeds (sentNoticeSequence = 1).
        currentTime = currentTime.add(const Duration(seconds: 60));
        tester.binding
            .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(OutlinedButton, 'Resend email'));
        await tester.pumpAndSettle(const Duration(seconds: 3));

        // 2nd resend fails with NetworkAuthException: must NOT show Email sent toast.
        currentTime = currentTime.add(const Duration(seconds: 60));
        tester.binding
            .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(OutlinedButton, 'Resend email'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(
          find.text('No connection. Check your network and try again.'),
          findsOneWidget,
        );
        expect(find.text('Email sent'), findsNothing);
        await tester.pumpAndSettle(const Duration(seconds: 3));
      },
    );
  });
}
