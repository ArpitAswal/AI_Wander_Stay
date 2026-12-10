import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_navigator.dart';
import 'package:wanderstay/core/router/app_router.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/go_router_app_navigator.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/core/storage/secure_storage_service.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_in_params.dart';
import 'package:wanderstay/features/auth/domain/entities/social_auth_types.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/email_verification_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/forgot_password_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_cubit.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_brand_header.dart';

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

  const AuthUser verifiedUser = AuthUser(
    uid: 'uid-1',
    email: 'alex@example.com',
    displayName: 'Alex Morgan',
    emailVerified: true,
  );

  const AuthUser unverifiedUser = AuthUser(
    uid: 'uid-1',
    email: 'alex@example.com',
    displayName: 'Alex Morgan',
    emailVerified: false,
  );

  setUpAll(() {
    registerFallbackValue(
      SignInParams(
        email: 'fallback@example.com',
        password: 'Password1!',
      ),
    );
  });

  Future<void> initRouter({
    String initialLocation = AppRoutes.signIn,
    bool rememberMe = false,
    String? rememberedEmail,
    String? rememberedPassword,
  }) async {
    await Injection.getIt.reset();
    mockAuth = _MockAuthRepository();
    mockPrefs = _MockPreferencesService();
    mockSecureStorage = _MockSecureStorageService();
    userController = StreamController<AuthUser?>.broadcast();

    when(() => mockAuth.userChanges).thenAnswer((_) => userController.stream);
    when(() => mockAuth.currentUser).thenReturn(null);
    when(() => mockAuth.lastVerificationSentAt).thenReturn(null);
    when(() => mockAuth.lastPasswordResetSentAt).thenReturn(null);
    when(() => mockAuth.pendingLink).thenReturn(null);
    when(() => mockAuth.cancelPendingLink()).thenReturn(null);
    when(() => mockAuth.consumeLastLinkWarning()).thenReturn(null);
    when(() => mockAuth.setLanguageCode(any())).thenAnswer((_) async {});
    when(() => mockPrefs.isOnboardingCompleted).thenReturn(true);
    when(() => mockPrefs.rememberMe).thenReturn(rememberMe);
    when(() => mockPrefs.rememberedEmail).thenReturn(rememberedEmail);
    when(() => mockPrefs.setRememberMe(any())).thenAnswer((_) async => true);
    when(() => mockPrefs.setRememberedEmail(any()))
        .thenAnswer((_) async => true);
    when(() => mockSecureStorage.readRememberedPassword())
        .thenAnswer((_) async => rememberedPassword);
    when(() => mockSecureStorage.writeRememberedPassword(any()))
        .thenAnswer((_) async {});

    sessionCubit = SessionCubit(mockAuth, mockPrefs);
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
      () => ForgotPasswordCubit(mockAuth),
    );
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

  Widget buildRouterSubject({
    Size size = const Size(390, 844),
    EdgeInsets viewInsets = EdgeInsets.zero,
  }) {
    return MediaQuery(
      data: MediaQueryData(
        size: size,
        viewInsets: viewInsets,
        disableAnimations: true,
      ),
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

  group('SignInScreen adaptive UI and flows', () {
    testWidgets(
      'validates email format and non-empty password without applying PasswordPolicy',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter();
        when(() => mockAuth.signInWithEmail(any())).thenAnswer((_) async {
          userController.add(verifiedUser);
          return verifiedUser;
        });

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        final Finder submitButton =
            find.widgetWithText(ElevatedButton, 'Log in');
        await tester.ensureVisible(submitButton);
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        expect(find.text('Enter your email address.'), findsOneWidget);
        expect(find.text('Enter your password.'), findsOneWidget);
        expect(editableFor(tester, 'Email').focusNode.hasFocus, isTrue);

        // Older short/whitespace password must still be accepted for sign-in.
        await tester.enterText(fieldByLabel('Email'), 'Alex@Example.com');
        await tester.enterText(fieldByLabel('Password'), ' old ');
        await tester.ensureVisible(submitButton);
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        final SignInParams captured = verify(
          () => mockAuth.signInWithEmail(captureAny()),
        ).captured.single as SignInParams;
        expect(captured.email, 'alex@example.com');
        expect(captured.password, ' old ');
      },
    );

    testWidgets(
      'shows booking context chip when opened with from target and routes unverified protected targets to verify-email',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter(
          initialLocation: '${AppRoutes.signIn}?from=%2Fbooking%2Fsummary',
        );
        when(() => mockAuth.signInWithEmail(any())).thenAnswer((_) async {
          userController.add(unverifiedUser);
          return unverifiedUser;
        });

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        expect(find.text('Log in to continue booking'), findsOneWidget);

        await tester.enterText(fieldByLabel('Email'), 'alex@example.com');
        await tester.enterText(fieldByLabel('Password'), 'Passw0rd!');
        await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
        await tester.pumpAndSettle();
        expect(find.text('Logged in successfully.'), findsOneWidget);
        await tester.pumpAndSettle(const Duration(seconds: 3));

        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          AppRoutes.verifyEmail,
        );
      },
    );

    testWidgets(
      'shows Logging in... overlay during submit and maps generic wrong credentials banner',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter();
        final Completer<AuthUser> completer = Completer<AuthUser>();
        when(() => mockAuth.signInWithEmail(any()))
            .thenAnswer((_) => completer.future);

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        await tester.enterText(fieldByLabel('Email'), 'alex@example.com');
        await tester.enterText(fieldByLabel('Password'), 'wrongpass');

        await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
        await tester.pump();
        await tester.pump();

        expect(find.text('Logging in...'), findsOneWidget);

        completer.completeError(const InvalidCredentialsAuthException());
        await tester.pumpAndSettle();

        expect(find.text('Logging in...'), findsNothing);
        expect(find.text('Invalid email or password.'), findsOneWidget);
      },
    );

    testWidgets(
      'shows status message with support email and banner action on UserDisabledAuthException',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter();
        when(() => mockAuth.signInWithEmail(any()))
            .thenThrow(const UserDisabledAuthException());

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        await tester.enterText(fieldByLabel('Email'), 'alex@example.com');
        await tester.enterText(fieldByLabel('Password'), 'Passw0rd!');

        await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('This account has been disabled.'), findsOneWidget);
        expect(find.text('Contact support'), findsOneWidget);
        expect(
          find.text(
            'This account has been disabled. Contact ${AppConstants.supportEmail} for help.',
          ),
          findsOneWidget,
        );

        await tester.pumpAndSettle(const Duration(seconds: 5));
      },
    );

    testWidgets(
      'shows retryable banner on network error, preserves inputs, and retries',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter();
        int calls = 0;
        when(() => mockAuth.signInWithEmail(any())).thenAnswer((_) async {
          calls++;
          if (calls == 1) {
            throw const NetworkAuthException();
          }
          userController.add(verifiedUser);
          return verifiedUser;
        });

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        await tester.enterText(fieldByLabel('Email'), 'alex@example.com');
        await tester.enterText(fieldByLabel('Password'), 'Passw0rd!');

        await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
        await tester.pumpAndSettle();

        expect(
          find.text('Network error. Check your connection and try again.'),
          findsOneWidget,
        );
        expect(
            editableFor(tester, 'Email').controller.text, 'alex@example.com');

        await tester.tap(find.widgetWithText(TextButton, 'Retry'));
        await tester.pumpAndSettle();

        verify(() => mockAuth.signInWithEmail(any())).called(2);
        await tester.pumpAndSettle(const Duration(seconds: 3));
      },
    );

    testWidgets(
      'preserves from when switching to SignUp, opens ForgotPassword, and keeps Google no-op',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter(
          initialLocation: '${AppRoutes.signIn}?from=%2Fbooking%2Fsummary',
        );
        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(TextButton, 'Forgot password?'));
        await tester.pumpAndSettle();
        expect(find.text('Reset your password'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();
        expect(
          find.text('Welcome back. Sign in to view saved stays and bookings.'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Your session and saved credentials are encrypted on device.',
          ),
          findsOneWidget,
        );

        await tester.tap(
          find.widgetWithText(OutlinedButton, 'Continue with Google'),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsNothing);
        expect(
          find.text('Welcome back. Sign in to view saved stays and bookings.'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Your session and saved credentials are encrypted on device.',
          ),
          findsOneWidget,
        );

        await tester.ensureVisible(find.widgetWithText(TextButton, 'Sign up'));
        await tester.tap(find.widgetWithText(TextButton, 'Sign up'));
        await tester.pumpAndSettle();

        expect(find.text('Create account'), findsWidgets);
        expect(
          router
              .routerDelegate.currentConfiguration.uri.queryParameters['from'],
          '/booking/summary',
        );
      },
    );

    testWidgets(
      'renders Tablet Landscape, Tablet Portrait, Short Landscape, and keyboard insets cleanly without overflow',
      (WidgetTester tester) async {
        // Tablet Landscape
        tester.view.physicalSize = const Size(1100, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter();
        await tester.pumpWidget(
          buildRouterSubject(size: const Size(1100, 800)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Pick up right where you left off.'), findsOneWidget);
        expect(find.byIcon(Icons.arrow_back), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Tablet Portrait
        tester.view.physicalSize = const Size(768, 1024);
        await tester.pumpWidget(
          buildRouterSubject(size: const Size(768, 1024)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AuthHighlightStrip), findsOneWidget);
        expect(find.byIcon(Icons.arrow_back), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Short Landscape + Keyboard inset
        tester.view.physicalSize = const Size(680, 390);
        await tester.pumpWidget(
          buildRouterSubject(
            size: const Size(680, 390),
            viewInsets: const EdgeInsets.only(bottom: 180),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Pick up right where you left off.'), findsNothing);
        await tester
            .ensureVisible(find.widgetWithText(ElevatedButton, 'Log in'));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'restores remembered email and password from PreferencesService + SecureStorageService',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter(
          rememberMe: true,
          rememberedEmail: 'saved@example.com',
          rememberedPassword: 'SavedPass!1',
        );
        when(() => mockAuth.signInWithEmail(any())).thenAnswer((_) async {
          userController.add(verifiedUser);
          return verifiedUser;
        });

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        expect(
          editableFor(tester, 'Email').controller.text,
          'saved@example.com',
        );
        expect(editableFor(tester, 'Password').controller.text, 'SavedPass!1');
        expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);

        // Unchecking alone must not wipe saved credentials (prevents accidental tap loss).
        await tester.tap(find.byType(Checkbox));
        await tester.pumpAndSettle();

        verifyNever(() => mockPrefs.setRememberedEmail(null));
        verifyNever(() => mockSecureStorage.writeRememberedPassword(null));

        // Submitting login while unchecked commits removal of saved credentials.
        await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
        await tester.pumpAndSettle();

        verify(() => mockPrefs.setRememberMe(false)).called(1);
        verify(() => mockPrefs.setRememberedEmail(null)).called(1);
        verify(() => mockSecureStorage.writeRememberedPassword(null)).called(1);
        await tester.pumpAndSettle(const Duration(seconds: 3));
      },
    );

    testWidgets(
      'saves email and encrypted password on successful login when Remember me is checked',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter();
        when(() => mockAuth.signInWithEmail(any())).thenAnswer((_) async {
          userController.add(verifiedUser);
          return verifiedUser;
        });

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        await tester.tap(find.byType(Checkbox));
        await tester.pump();

        await tester.enterText(fieldByLabel('Email'), 'Alex@Example.com');
        await tester.enterText(fieldByLabel('Password'), 'Passw0rd!');

        await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
        await tester.pumpAndSettle();

        verify(() => mockPrefs.setRememberMe(true))
            .called(greaterThanOrEqualTo(1));
        verify(() => mockPrefs.setRememberedEmail('alex@example.com'))
            .called(1);
        verify(() => mockSecureStorage.writeRememberedPassword('Passw0rd!'))
            .called(1);
        await tester.pumpAndSettle(const Duration(seconds: 3));
      },
    );

    testWidgets(
      'preserves from parameter on back fallback and updates pending link in-place on Google accountExists',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter(
          initialLocation: '${AppRoutes.signIn}?from=%2Fexplore',
        );
        when(() => mockAuth.pendingLink).thenReturn(
          const PendingLink(
            email: 'alex@example.com',
            provider: AuthProviderType.google,
          ),
        );
        when(() => mockAuth.signInWithGoogle()).thenThrow(
          const AccountExistsWithDifferentCredentialAuthException(),
        );

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Continue with Google'));
        await tester.tap(find.text('Continue with Google'));
        await tester.pumpAndSettle();

        // Stays on SignInScreen in-place and shows the pending-link banner.
        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.signIn,
        );
        expect(
          find.text(
            'Log in with your password to link Google to alex@example.com.',
          ),
          findsOneWidget,
        );

        // Editing email away cancels the pending link banner cleanly.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Email'),
          'other@example.com',
        );
        await tester.pumpAndSettle();
        verify(() => mockAuth.cancelPendingLink()).called(1);
        expect(
          find.text(
            'Log in with your password to link Google to alex@example.com.',
          ),
          findsNothing,
        );

        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();

        final Uri currentUri = router.routeInformationProvider.value.uri;
        expect(currentUri.path, AppRoutes.auth);
        expect(currentUri.queryParameters['from'], '/explore');
      },
    );

    testWidgets(
      'shows Google linked toast on matching password login and warning toast on link failure',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter();
        PendingLink? activePending = const PendingLink(
          email: 'alex@example.com',
          provider: AuthProviderType.google,
        );
        when(() => mockAuth.pendingLink).thenAnswer((_) => activePending);
        when(() => mockAuth.cancelPendingLink()).thenAnswer((_) {
          activePending = null;
        });
        when(() => mockAuth.signInWithEmail(any())).thenAnswer((_) async {
          activePending = null;
          userController.add(verifiedUser);
          return verifiedUser;
        });
        when(() => mockAuth.consumeLastLinkWarning())
            .thenReturn(AuthErrorKey.credentialAlreadyInUse);

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Log in with your password to link Google to alex@example.com.',
          ),
          findsOneWidget,
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'),
          'Passw0rd!',
        );
        final Finder loginBtn = find.widgetWithText(ElevatedButton, 'Log in');
        await tester.ensureVisible(loginBtn);
        await tester.tap(loginBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(
          find.text("Signed in, but this Google account couldn't be linked."),
          findsOneWidget,
        );
        await tester.pumpAndSettle(const Duration(seconds: 5));
        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.explore,
        );
      },
    );
  });
}
