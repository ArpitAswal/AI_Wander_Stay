import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wanderstay/app.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_navigator.dart';
import 'package:wanderstay/core/router/app_router.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/go_router_app_navigator.dart';
import 'package:wanderstay/core/settings/app_settings_cubit.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_in_params.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/email_verification_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_cubit.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';
import 'package:wanderstay/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:wanderstay/features/profile/presentation/viewmodels/user_profile_cubit.dart';
import 'package:wanderstay/features/profile/presentation/widgets/profile_identity_card.dart';
import 'package:wanderstay/features/profile/presentation/widgets/profile_preferences_card.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockUserProfileRepository extends Mock
    implements UserProfileRepository {}

void main() {
  late _MockAuthRepository mockAuth;
  late _MockUserProfileRepository mockProfileRepo;
  late PreferencesService prefs;
  late StreamController<AuthUser?> userController;
  late StreamController<UserProfile?> profileController;
  late SessionCubit sessionCubit;
  late UserProfileCubit userProfileCubit;
  late AppSettingsCubit appSettingsCubit;
  late GoRouter router;
  late int cleanupHookCalls;

  const AuthUser unverifiedUser = AuthUser(
    uid: 'u1',
    email: 'alex@example.com',
    displayName: 'Alex Traveler',
    emailVerified: false,
  );

  const AuthUser verifiedUser = AuthUser(
    uid: 'u1',
    email: 'alex@example.com',
    displayName: 'Alex Traveler',
    emailVerified: true,
  );

  const AuthUser emailFallbackUser = AuthUser(
    uid: 'u2',
    email: 'priya.sharma@example.com',
    displayName: '',
    emailVerified: true,
  );

  setUpAll(() {
    PackageInfo.setMockInitialValues(
      appName: 'WanderStay',
      packageName: 'com.wanderstay.app',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    registerFallbackValue(
      SignInParams(
        email: 'fallback@example.com',
        password: 'Password1!',
      ),
    );
    registerFallbackValue(unverifiedUser);
  });

  Future<void> initRouter({
    AuthUser? user,
    Map<String, Object> initialPrefs = const <String, Object>{
      'onboarding_completed': true,
    },
    Future<void> Function()? onSignOutCleanup,
    Object? syncError,
  }) async {
    await Injection.getIt.reset();
    cleanupHookCalls = 0;
    SharedPreferences.setMockInitialValues(initialPrefs);
    prefs = await PreferencesService.init();

    mockAuth = _MockAuthRepository();
    mockProfileRepo = _MockUserProfileRepository();
    userController = StreamController<AuthUser?>.broadcast();
    profileController = StreamController<UserProfile?>.broadcast();

    when(() => mockAuth.userChanges).thenAnswer((_) => userController.stream);
    when(() => mockAuth.currentUser).thenReturn(user);
    when(() => mockAuth.lastVerificationSentAt).thenReturn(null);
    when(() => mockAuth.lastPasswordResetSentAt).thenReturn(null);
    when(() => mockAuth.pendingLink).thenReturn(null);
    when(() => mockAuth.cancelPendingLink()).thenReturn(null);
    when(() => mockAuth.consumeLastLinkWarning()).thenReturn(null);
    when(() => mockAuth.setLanguageCode(any())).thenAnswer((_) async {});
    when(() => mockAuth.signOut()).thenAnswer((_) async {});
    when(() => mockProfileRepo.watchProfile(any()))
        .thenAnswer((_) => profileController.stream);
    when(() => mockProfileRepo.syncUserProfile(any())).thenAnswer(
      (Invocation inv) async {
        if (syncError != null) throw syncError;
        return UserProfile.fromAuthUser(
          inv.positionalArguments.first as AuthUser,
        );
      },
    );
    when(() => mockProfileRepo.clearLocalProfile(any()))
        .thenAnswer((_) async {});

    appSettingsCubit = AppSettingsCubit(prefs);
    sessionCubit = SessionCubit(
      mockAuth,
      prefs,
      onSignOutCleanup: onSignOutCleanup ??
          () async {
            cleanupHookCalls++;
            await mockProfileRepo.clearLocalProfile();
          },
    );
    userProfileCubit = UserProfileCubit(mockProfileRepo, sessionCubit);

    router = AppRouter.create(
      preferencesService: prefs,
      sessionCubit: sessionCubit,
      initialLocation: AppRoutes.profile,
    );

    Injection.getIt.registerSingleton<PreferencesService>(prefs);
    Injection.getIt.registerSingleton<AuthRepository>(mockAuth);
    Injection.getIt.registerSingleton<UserProfileRepository>(mockProfileRepo);
    Injection.getIt.registerSingleton<AppSettingsCubit>(appSettingsCubit);
    Injection.getIt.registerSingleton<SessionCubit>(sessionCubit);
    Injection.getIt.registerSingleton<UserProfileCubit>(userProfileCubit);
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
  }

  tearDown(() async {
    router.dispose();
    await userProfileCubit.close();
    await sessionCubit.close();
    await appSettingsCubit.close();
    await profileController.close();
    await userController.close();
    await Injection.getIt.reset();
  });

  Widget buildSubject({Size size = const Size(390, 844)}) {
    return MediaQuery(
      data: MediaQueryData(size: size, disableAnimations: true),
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<AppSettingsCubit>.value(value: appSettingsCubit),
          BlocProvider<UserProfileCubit>.value(value: userProfileCubit),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          localizationsDelegates: AppLocalization.localizationsDelegates,
          supportedLocales: AppLocalization.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
  }

  group('ProfileScreen', () {
    testWidgets(
      'guest state shows guest card, hides Sign out, pushes AuthScreen with from=/profile, and returns to Profile after sign-in',
      (WidgetTester tester) async {
        await initRouter(user: null);
        when(() => mockAuth.signInWithEmail(any())).thenAnswer((_) async {
          userController.add(verifiedUser);
          return verifiedUser;
        });

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        expect(find.text('Log in to see your profile'), findsOneWidget);
        expect(find.text('Bookings and saved stays sync across devices.'),
            findsOneWidget);
        expect(find.text('Sign out'), findsNothing);
        expect(find.text('WanderStay v1.0.0'), findsOneWidget);

        await tester
            .tap(find.widgetWithText(ElevatedButton, 'Log in or sign up'));
        await tester.pumpAndSettle();

        expect(
          router
              .routerDelegate.currentConfiguration.matches.last.matchedLocation,
          AppRoutes.auth,
        );
        // Opened with from=/profile -> Close button visible, Continue as guest hidden.
        expect(find.byIcon(Icons.close), findsOneWidget);
        expect(find.text('Continue as guest'), findsNothing);

        await tester.tap(find.text('Continue with email'));
        await tester.pumpAndSettle();

        // Coming from /profile must NOT show the booking chip.
        expect(find.text('Log in to continue booking'), findsNothing);

        await tester.enterText(
          find.ancestor(
            of: find.text('Email'),
            matching: find.byType(TextFormField),
          ),
          'alex@example.com',
        );
        await tester.enterText(
          find.ancestor(
            of: find.text('Password'),
            matching: find.byType(TextFormField),
          ),
          'Passw0rd!',
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
        await tester.pumpAndSettle(const Duration(seconds: 3));

        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.profile,
        );
        expect(find.text('Alex Traveler'), findsOneWidget);
        expect(find.text('AT'), findsOneWidget);
        expect(find.text('Email verified'), findsOneWidget);
      },
    );

    testWidgets(
      'unverified signed-in user sees initials, unverified chip, verify banner, opens verify-email without booking chip, and returns verified',
      (WidgetTester tester) async {
        await initRouter(user: unverifiedUser);
        when(() => mockAuth.reloadUser()).thenAnswer((_) async => verifiedUser);

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        expect(find.text('AT'), findsOneWidget);
        expect(find.text('Alex Traveler'), findsOneWidget);
        expect(find.text('alex@example.com'), findsOneWidget);
        expect(find.text('Email not verified'), findsOneWidget);
        expect(find.text('Verify your email to request bookings.'),
            findsOneWidget);

        await tester.tap(find.widgetWithText(TextButton, 'Verify'));
        await tester.pumpAndSettle();

        expect(
          router
              .routerDelegate.currentConfiguration.matches.last.matchedLocation,
          AppRoutes.verifyEmail,
        );
        expect(find.text('Verify to continue booking'), findsNothing);

        await tester.tap(find.widgetWithText(ElevatedButton, "I've verified"));
        await tester.pumpAndSettle();

        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.profile,
        );
        expect(find.text('Email verified'), findsOneWidget);
        expect(
            find.text('Verify your email to request bookings.'), findsNothing);
      },
    );

    testWidgets(
      'falls back to email local-part when displayName is empty and opens Terms & Privacy',
      (WidgetTester tester) async {
        await initRouter(user: emailFallbackUser);

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        expect(find.text('priya.sharma'), findsOneWidget);
        expect(find.text('P'), findsOneWidget);

        await tester.ensureVisible(find.text('Terms of Service'));
        await tester.tap(find.text('Terms of Service'));
        await tester.pumpAndSettle();

        expect(
          router
              .routerDelegate.currentConfiguration.matches.last.matchedLocation,
          '/legal/terms',
        );
      },
    );

    testWidgets(
      'updates Theme and Hindi Locale live through WanderStayApp and persists across restarts',
      (WidgetTester tester) async {
        await initRouter(user: verifiedUser);
        final GlobalKey<ScaffoldMessengerState> messengerKey =
            GlobalKey<ScaffoldMessengerState>();

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          WanderStayApp(
            router: router,
            scaffoldMessengerKey: messengerKey,
            sessionCubit: sessionCubit,
            appSettingsCubit: appSettingsCubit,
          ),
        );
        await tester.pumpAndSettle();

        // Switch theme to Dark via SegmentedButton.
        await tester.ensureVisible(find.text('Dark'));
        await tester.tap(find.text('Dark'));
        await tester.pumpAndSettle();

        expect(appSettingsCubit.state.themeMode, ThemeMode.dark);
        expect(prefs.themeModeCode, 'dark');

        // Open Language bottom sheet -> select हिन्दी.
        await tester.ensureVisible(find.text('Language'));
        await tester.tap(find.text('Language'));
        await tester.pumpAndSettle();

        expect(find.text('हिन्दी'), findsOneWidget);
        await tester.tap(find.text('हिन्दी'));
        await tester.pumpAndSettle();

        expect(appSettingsCubit.state.locale, const Locale('hi'));
        expect(prefs.localeCode, 'hi');
        expect(find.text('प्राथमिकताएं'.toUpperCase()), findsOneWidget);
        expect(find.text('कानूनी जानकारी'.toUpperCase()), findsOneWidget);

        // Switch back to Auto -> device default restored.
        await tester.tap(find.text('भाषा'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('ऑटो').last);
        await tester.pumpAndSettle();

        expect(appSettingsCubit.state.locale, isNull);
        expect(prefs.localeCode, isNull);
        expect(find.text('PREFERENCES'), findsOneWidget);
      },
    );

    testWidgets(
      'renders two-column layout on wide tablet landscape beside rail, cancels cleanly, and signs out to Explore on confirm while keeping settings',
      (WidgetTester tester) async {
        await initRouter(
          user: verifiedUser,
          initialPrefs: const <String, Object>{
            'onboarding_completed': true,
            'settings.theme_mode': 'dark',
            'settings.locale': 'en',
          },
        );
        tester.view.physicalSize = const Size(1100, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildSubject(size: const Size(1100, 800)));
        await tester.pumpAndSettle();

        expect(find.byType(NavigationRail), findsOneWidget);
        final Offset userCardTopLeft =
            tester.getTopLeft(find.byType(ProfileUserCard));
        final Offset prefsCardTopLeft =
            tester.getTopLeft(find.byType(ProfilePreferencesCard));
        expect(prefsCardTopLeft.dx, greaterThan(userCardTopLeft.dx));

        // Tap Sign out -> Cancel keeps user signed in on Profile.
        await tester.tap(find.widgetWithText(OutlinedButton, 'Sign out'));
        await tester.pumpAndSettle();
        expect(find.text('Sign out of WanderStay?'), findsOneWidget);
        await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
        await tester.pumpAndSettle();
        verifyNever(() => mockAuth.signOut());
        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.profile,
        );

        // Tap Sign out -> Confirm runs cleanup + signOut, keeps device settings, and goes to Explore.
        await tester.tap(find.widgetWithText(OutlinedButton, 'Sign out'));
        await tester.pumpAndSettle();
        final ModalRoute<dynamic>? dialogRoute = ModalRoute.of(
          tester.element(find.text('Sign out of WanderStay?')),
        );
        expect(
          dialogRoute?.settings.name,
          AppRouteNames.signOutConfirmDialog,
        );

        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign out'));
        await tester.pumpAndSettle();

        verify(() => mockAuth.signOut()).called(1);
        expect(cleanupHookCalls, 1);
        expect(sessionCubit.state.isGuest, isTrue);
        expect(appSettingsCubit.state.themeMode, ThemeMode.dark);
        expect(appSettingsCubit.state.locale, const Locale('en'));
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

        await tester
            .ensureVisible(find.widgetWithText(OutlinedButton, 'Sign out'));
        await tester.tap(find.widgetWithText(OutlinedButton, 'Sign out'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign out'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text("Couldn't sign out. Try again."), findsOneWidget);
        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.profile,
        );
        expect(sessionCubit.state.isVerified, isTrue);

        await tester.pumpAndSettle(const Duration(seconds: 5));
      },
    );

    testWidgets(
      'displays linked Google + Email provider chips and renders initials safely if photoUrl fails offline',
      (WidgetTester tester) async {
        const AuthUser linkedUser = AuthUser(
          uid: 'u-linked',
          email: 'alex@example.com',
          displayName: 'Alex Traveler',
          emailVerified: true,
          photoUrl: 'https://invalid.example.test/avatar.png',
          providers: <AuthProviderType>[
            AuthProviderType.password,
            AuthProviderType.google,
          ],
        );
        await initRouter(user: linkedUser);

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        expect(find.text('Email verified'), findsOneWidget);
        expect(find.text('Email'), findsOneWidget);
        expect(find.text('Google'), findsOneWidget);
        expect(find.text('AT'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'shows permission-denied sync error banner with Contact support action on ProfileScreen',
      (WidgetTester tester) async {
        await initRouter(
          user: verifiedUser,
          syncError: const FirestorePermissionDeniedException(),
        );

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Cloud sync was blocked by server permissions. Contact support@wanderstay.app for help.',
          ),
          findsOneWidget,
        );
        expect(find.text('Contact support'), findsOneWidget);
      },
    );
  });
}
