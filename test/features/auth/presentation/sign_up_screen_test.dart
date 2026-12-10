import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_navigator.dart';
import 'package:wanderstay/core/router/app_router.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/go_router_app_navigator.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_up_params.dart';
import 'package:wanderstay/features/auth/domain/entities/social_auth_types.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/email_verification_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_cubit.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_brand_header.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockPreferencesService extends Mock implements PreferencesService {}

void main() {
  late _MockAuthRepository mockAuth;
  late _MockPreferencesService mockPrefs;
  late StreamController<AuthUser?> userController;
  late SessionCubit sessionCubit;
  late GoRouter router;

  const AuthUser unverifiedUser = AuthUser(
    uid: 'uid-1',
    email: 'alex@example.com',
    displayName: 'Alex Morgan',
    emailVerified: false,
  );

  setUpAll(() {
    registerFallbackValue(
      SignUpParams(
        name: 'Fallback User',
        email: 'fallback@example.com',
        password: 'Password1!',
      ),
    );
  });

  setUp(() async {
    await Injection.getIt.reset();
    mockAuth = _MockAuthRepository();
    mockPrefs = _MockPreferencesService();
    userController = StreamController<AuthUser?>.broadcast();

    when(() => mockAuth.userChanges).thenAnswer((_) => userController.stream);
    when(() => mockAuth.currentUser).thenReturn(null);
    when(() => mockAuth.lastVerificationSentAt).thenReturn(null);
    when(() => mockAuth.pendingLink).thenReturn(null);
    when(() => mockAuth.cancelPendingLink()).thenReturn(null);
    when(() => mockAuth.consumeLastLinkWarning()).thenReturn(null);
    when(() => mockAuth.setLanguageCode(any())).thenAnswer((_) async {});
    when(() => mockPrefs.isOnboardingCompleted).thenReturn(true);

    sessionCubit = SessionCubit(mockAuth, mockPrefs);

    router = AppRouter.create(
      preferencesService: mockPrefs,
      sessionCubit: sessionCubit,
      initialLocation: AppRoutes.signUp,
    );

    Injection.getIt.registerSingleton<PreferencesService>(mockPrefs);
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
      () => EmailVerificationCubit(mockAuth, sessionCubit),
    );
    Injection.getIt.registerSingleton<GoRouter>(router);
    Injection.getIt.registerSingleton<AppNavigator>(
      GoRouterAppNavigator(router),
    );
  });

  tearDown(() async {
    rootBundle.clear();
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

  Future<void> settleRouteWithAssetLoad(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    for (int i = 0;
        i < 40 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
        i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  group('SignUpScreen adaptive UI and flows', () {
    testWidgets(
      'validates inputs on submit and focuses the first invalid field',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        final Finder submitButton = find.widgetWithText(
          ElevatedButton,
          'Create account',
        );
        await tester.ensureVisible(submitButton);
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        expect(find.text('Enter your full name.'), findsOneWidget);
        expect(find.text('Enter your email address.'), findsOneWidget);
        expect(
            find.text('Meet all password requirements above.'), findsOneWidget);
        expect(editableFor(tester, 'Full name').focusNode.hasFocus, isTrue);

        // Fix name and enter an invalid email -> focus moves to Email.
        await tester.enterText(fieldByLabel('Full name'), 'Alex Morgan');
        await tester.enterText(fieldByLabel('Email'), 'not-an-email');
        await tester.ensureVisible(submitButton);
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        expect(find.text('Enter a valid email address.'), findsOneWidget);
        expect(editableFor(tester, 'Email').focusNode.hasFocus, isTrue);
      },
    );

    testWidgets(
      'updates password strength checklist live as user types',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.check_circle), findsNothing);
        expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(5));

        await tester.enterText(fieldByLabel('Password'), 'abc');
        await tester.pump();
        expect(find.byIcon(Icons.check_circle), findsOneWidget);

        await tester.enterText(fieldByLabel('Password'), 'Passw0rd!');
        await tester.pump();
        expect(find.byIcon(Icons.check_circle), findsNWidgets(5));
        expect(find.byIcon(Icons.radio_button_unchecked), findsNothing);
      },
    );

    testWidgets(
      'opens Terms and Privacy Policy legal screens and preserves typed form input',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        await tester.enterText(fieldByLabel('Full name'), 'Alex Morgan');
        await tester.enterText(fieldByLabel('Email'), 'alex@example.com');
        await tester.pump();

        await tester.ensureVisible(
          find.textContaining('Terms', findRichText: true),
        );
        await tester.tapOnText(find.textRange.ofSubstring('Terms'));
        await settleRouteWithAssetLoad(tester);

        expect(find.text('Terms of Service'), findsWidgets);

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        expect(find.text('Create account'), findsWidgets);
        expect(
          editableFor(tester, 'Full name').controller.text,
          'Alex Morgan',
        );
        expect(
          editableFor(tester, 'Email').controller.text,
          'alex@example.com',
        );

        await tester.ensureVisible(
          find.textContaining('Privacy Policy', findRichText: true),
        );
        await tester.tapOnText(find.textRange.ofSubstring('Privacy'));
        await settleRouteWithAssetLoad(tester);

        expect(find.text('Privacy Policy'), findsWidgets);
      },
    );

    testWidgets(
      'unfocuses active text field before opening Terms and keeps keyboard closed when returning',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        await tester.tap(fieldByLabel('Email'));
        await tester.pump();
        expect(editableFor(tester, 'Email').focusNode.hasFocus, isTrue);

        await tester.ensureVisible(
          find.textContaining('Terms', findRichText: true),
        );
        await tester.tapOnText(find.textRange.ofSubstring('Terms'));
        await settleRouteWithAssetLoad(tester);

        expect(find.text('Terms of Service'), findsWidgets);

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        expect(editableFor(tester, 'Email').focusNode.hasFocus, isFalse);
      },
    );

    testWidgets(
      'keeps active text field focus when dragging to scroll',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          buildRouterSubject(
            viewInsets: const EdgeInsets.only(bottom: 320),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(fieldByLabel('Email'));
        await tester.pump();
        expect(editableFor(tester, 'Email').focusNode.hasFocus, isTrue);

        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -140),
        );
        await tester.pumpAndSettle();

        expect(editableFor(tester, 'Email').focusNode.hasFocus, isTrue);
      },
    );

    testWidgets(
      'shows localized Creating account... overlay during submit and dismisses on failure',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final Completer<AuthUser> completer = Completer<AuthUser>();
        when(() => mockAuth.signUpWithEmail(any()))
            .thenAnswer((_) => completer.future);

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        await tester.enterText(fieldByLabel('Full name'), 'Alex Morgan');
        await tester.enterText(fieldByLabel('Email'), 'alex@example.com');
        await tester.enterText(fieldByLabel('Password'), 'Passw0rd!');

        final Finder submitButton = find.widgetWithText(
          ElevatedButton,
          'Create account',
        );
        await tester.ensureVisible(submitButton);
        await tester.tap(submitButton);
        await tester.pump();
        await tester.pump();

        expect(find.text('Creating account...'), findsOneWidget);

        completer.completeError(const NetworkAuthException());
        await tester.pumpAndSettle();

        expect(find.text('Creating account...'), findsNothing);
        expect(
          find.text('Network error. Check your connection and try again.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'shows inline Log in action for emailAlreadyInUse and prefills email on SignInScreen',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        when(() => mockAuth.signUpWithEmail(any()))
            .thenThrow(const EmailAlreadyInUseAuthException());

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        await tester.enterText(fieldByLabel('Full name'), 'Alex Morgan');
        await tester.enterText(fieldByLabel('Email'), 'alex@example.com');
        await tester.enterText(fieldByLabel('Password'), 'Passw0rd!');

        final Finder submitButton = find.widgetWithText(
          ElevatedButton,
          'Create account',
        );
        await tester.ensureVisible(submitButton);
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        expect(
          find.text(
            'An account already exists with this email. Log in with email or Google.',
          ),
          findsOneWidget,
        );
        // Single Log in button in the bottom footer (no duplicate banner button).
        final Finder loginButtons = find.widgetWithText(TextButton, 'Log in');
        expect(loginButtons, findsOneWidget);

        await tester.ensureVisible(loginButtons);
        await tester.tap(loginButtons);
        await tester.pumpAndSettle();

        expect(
          find.text('Welcome back. Sign in to view saved stays and bookings.'),
          findsOneWidget,
        );
        expect(
          editableFor(tester, 'Email').controller.text,
          'alex@example.com',
        );
      },
    );

    testWidgets(
      'shows retryable banner on network failure and retries sign-up',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        int calls = 0;
        when(() => mockAuth.signUpWithEmail(any())).thenAnswer((_) async {
          calls++;
          if (calls == 1) {
            throw const NetworkAuthException();
          }
          userController.add(unverifiedUser);
          return unverifiedUser;
        });

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        await tester.enterText(fieldByLabel('Full name'), 'Alex Morgan');
        await tester.enterText(fieldByLabel('Email'), 'alex@example.com');
        await tester.enterText(fieldByLabel('Password'), 'Passw0rd!');

        final Finder submitButton = find.widgetWithText(
          ElevatedButton,
          'Create account',
        );
        await tester.ensureVisible(submitButton);
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        expect(
          find.text('Network error. Check your connection and try again.'),
          findsOneWidget,
        );
        final Finder retryButton = find.widgetWithText(TextButton, 'Retry');
        expect(retryButton, findsOneWidget);

        await tester.ensureVisible(retryButton);
        await tester.tap(retryButton);
        await tester.pumpAndSettle();

        verify(() => mockAuth.signUpWithEmail(any())).called(2);
      },
    );

    testWidgets(
      'renders Tablet Landscape split layout cleanly without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1100, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester
            .pumpWidget(buildRouterSubject(size: const Size(1100, 800)));
        await tester.pumpAndSettle();

        expect(find.text('Curated stays, booked in a minute.'), findsOneWidget);
        expect(find.text('Create account'), findsWidgets);
        expect(find.byIcon(Icons.arrow_back), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders Tablet Portrait layout with trust strip and back button cleanly',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(768, 1024);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester
            .pumpWidget(buildRouterSubject(size: const Size(768, 1024)));
        await tester.pumpAndSettle();

        expect(find.byType(AuthHighlightStrip), findsOneWidget);
        expect(find.byIcon(Icons.arrow_back), findsOneWidget);
        expect(find.text('Curated stays, booked in a minute.'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'keeps Short Landscape single-column and keyboard insets scrollable without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(680, 390);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          buildRouterSubject(
            size: const Size(680, 390),
            viewInsets: const EdgeInsets.only(bottom: 180),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Curated stays, booked in a minute.'), findsNothing);
        expect(find.byIcon(Icons.arrow_back), findsOneWidget);

        final Finder submitButton = find.widgetWithText(
          ElevatedButton,
          'Create account',
        );
        await tester.ensureVisible(submitButton);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'keeps mobile portrait form scrollable above open keyboard without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          buildRouterSubject(
            viewInsets: const EdgeInsets.only(bottom: 320),
          ),
        );
        await tester.pumpAndSettle();

        final Finder submitButton = find.widgetWithText(
          ElevatedButton,
          'Create account',
        );
        await tester.ensureVisible(submitButton);
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.arrow_back), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Continue with Google on SignUpScreen routes accountExists to SignInScreen with pending link banner',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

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

        final Finder googleButton = find.widgetWithText(
          OutlinedButton,
          'Continue with Google',
        );
        await tester.ensureVisible(googleButton);
        await tester.tap(googleButton);
        await tester.pumpAndSettle();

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
      },
    );

    testWidgets(
      'navigates to verify-email (not explore) when SignUpScreen is pushed from AuthScreen',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await Injection.getIt.reset();
        userController = StreamController<AuthUser?>.broadcast();
        when(() => mockAuth.userChanges)
            .thenAnswer((_) => userController.stream);
        when(() => mockAuth.currentUser).thenReturn(null);
        when(() => mockAuth.lastVerificationSentAt).thenReturn(null);
        when(() => mockAuth.pendingLink).thenReturn(null);
        when(() => mockAuth.cancelPendingLink()).thenReturn(null);
        when(() => mockAuth.consumeLastLinkWarning()).thenReturn(null);
        when(() => mockAuth.setLanguageCode(any())).thenAnswer((_) async {});
        when(() => mockAuth.signUpWithEmail(any())).thenAnswer((_) async {
          userController.add(unverifiedUser);
          return unverifiedUser;
        });

        sessionCubit = SessionCubit(mockAuth, mockPrefs);
        router = AppRouter.create(
          preferencesService: mockPrefs,
          sessionCubit: sessionCubit,
          initialLocation: AppRoutes.auth,
        );
        Injection.getIt.registerSingleton<PreferencesService>(mockPrefs);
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
          () => EmailVerificationCubit(mockAuth, sessionCubit),
        );
        Injection.getIt.registerSingleton<GoRouter>(router);
        Injection.getIt.registerSingleton<AppNavigator>(
          GoRouterAppNavigator(router),
        );

        await tester.pumpWidget(buildRouterSubject());
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Create account'));
        await tester.tap(find.text('Create account'));
        await tester.pumpAndSettle();

        await tester.enterText(fieldByLabel('Full name'), 'Alex Morgan');
        await tester.enterText(fieldByLabel('Email'), 'alex@example.com');
        await tester.enterText(fieldByLabel('Password'), 'Passw0rd!');

        final Finder submitButton = find.widgetWithText(
          ElevatedButton,
          'Create account',
        );
        await tester.ensureVisible(submitButton);
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        expect(find.text('Verify your email'), findsOneWidget);
        expect(
          find.text('Account created! Please verify your email.'),
          findsOneWidget,
        );
        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.verifyEmail,
        );
        await tester.pumpAndSettle(const Duration(seconds: 3));
      },
    );
  });
}
