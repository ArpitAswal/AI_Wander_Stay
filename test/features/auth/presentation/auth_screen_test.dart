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
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_cubit.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockPreferencesService extends Mock implements PreferencesService {}

void main() {
  late _MockAuthRepository mockAuth;
  late _MockPreferencesService mockPrefs;
  late StreamController<AuthUser?> userController;
  late SessionCubit sessionCubit;
  late GoRouter router;
  late GlobalKey<ScaffoldMessengerState> messengerKey;

  Future<void> initRouter({String initialLocation = AppRoutes.auth}) async {
    await Injection.getIt.reset();
    mockAuth = _MockAuthRepository();
    mockPrefs = _MockPreferencesService();
    userController = StreamController<AuthUser?>.broadcast();
    messengerKey = GlobalKey<ScaffoldMessengerState>();

    when(() => mockAuth.userChanges).thenAnswer((_) => userController.stream);
    when(() => mockAuth.currentUser).thenReturn(null);
    when(() => mockPrefs.isOnboardingCompleted).thenReturn(true);

    sessionCubit = SessionCubit(mockAuth, mockPrefs);
    router = AppRouter.create(
      preferencesService: mockPrefs,
      sessionCubit: sessionCubit,
      scaffoldMessengerKey: messengerKey,
      initialLocation: initialLocation,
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
    Injection.getIt.registerSingleton<GlobalKey<ScaffoldMessengerState>>(
      messengerKey,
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

  Widget buildApp({
    required Size size,
    bool isDark = false,
  }) {
    return MediaQuery(
      data: MediaQueryData(size: size, disableAnimations: true),
      child: MaterialApp.router(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        scaffoldMessengerKey: messengerKey,
        localizationsDelegates: AppLocalization.localizationsDelegates,
        supportedLocales: AppLocalization.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  group('AuthScreen Stitch adaptive UI and navigation flows', () {
    testWidgets(
      'renders Mobile Portrait Light cleanly with all actions and no close icon at root',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter();
        await tester.pumpWidget(buildApp(size: const Size(390, 844)));
        await tester.pumpAndSettle();

        expect(find.text('WanderStay'), findsOneWidget);
        expect(find.text('Find your next stay'), findsOneWidget);
        expect(find.text('Get started'), findsOneWidget);
        expect(find.text('Continue with Google'), findsOneWidget);
        expect(find.text('Continue with Apple'), findsOneWidget);
        expect(find.text('Continue with email'), findsOneWidget);
        expect(find.text('Create account'), findsOneWidget);
        expect(find.text('Continue as guest'), findsOneWidget);
        expect(find.byIcon(Icons.close), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders Mobile Portrait Dark cleanly without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter();
        await tester.pumpWidget(
          buildApp(size: const Size(390, 844), isDark: true),
        );
        await tester.pumpAndSettle();

        expect(find.text('Get started'), findsOneWidget);
        expect(find.text('Continue with Apple'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders Tablet Portrait Light and Dark layouts cleanly without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(768, 1024);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter();
        await tester.pumpWidget(buildApp(size: const Size(768, 1024)));
        await tester.pumpAndSettle();

        expect(find.text('WanderStay'), findsOneWidget);
        expect(find.text('Curated stays'), findsOneWidget);
        expect(find.text('Get started'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          buildApp(size: const Size(768, 1024), isDark: true),
        );
        await tester.pumpAndSettle();
        expect(find.text('Transparent pricing'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders Tablet Landscape Light and Dark two-pane layouts cleanly',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1194, 1024);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter();
        await tester.pumpWidget(buildApp(size: const Size(1194, 1024)));
        await tester.pumpAndSettle();

        // Brand pane is side-by-side to the left of the auth card.
        final double brandX = tester.getTopLeft(find.text('WanderStay')).dx;
        final double cardX = tester.getTopLeft(find.text('Get started')).dx;
        expect(brandX, lessThan(cardX));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          buildApp(size: const Size(1194, 1024), isDark: true),
        );
        await tester.pumpAndSettle();
        expect(find.text('Find your next stay'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders short landscape viewport cleanly without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(680, 390);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter();
        await tester.pumpWidget(buildApp(size: const Size(680, 390)));
        await tester.pumpAndSettle();

        expect(find.text('WanderStay'), findsOneWidget);
        expect(find.text('Continue with email'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'routes to Sign In, Sign Up, shows social coming soon feedback, and exits as guest',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter();
        await tester.pumpWidget(buildApp(size: const Size(390, 844)));
        await tester.pumpAndSettle();

        // Social stub feedback via StatusMessage overlay.
        await tester.tap(find.text('Continue with Google'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Google sign-in is coming soon.'), findsOneWidget);
        await tester.pumpAndSettle(const Duration(seconds: 5));

        // Email login -> Sign In screen.
        await tester.ensureVisible(find.text('Continue with email'));
        await tester.tap(find.text('Continue with email'));
        await tester.pumpAndSettle();
        expect(
          find.text('Welcome back. Sign in to view saved stays and bookings.'),
          findsOneWidget,
        );

        // Pop back to AuthScreen.
        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();
        expect(find.text('Get started'), findsOneWidget);

        // Create account -> Sign Up screen.
        await tester.ensureVisible(find.text('Create account'));
        await tester.tap(find.text('Create account'));
        await tester.pumpAndSettle();
        expect(find.text('Create account'), findsWidgets);
        expect(find.text('Full name'), findsOneWidget);

        // Navigate back and continue as guest -> Explore.
        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Continue as guest'));
        await tester.tap(find.text('Continue as guest'));
        await tester.pumpAndSettle();
        expect(find.text('Explore'), findsWidgets);
      },
    );

    testWidgets(
      'shows close button when pushed modally over Explore and pops cleanly',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter(initialLocation: AppRoutes.explore);
        await tester.pumpWidget(buildApp(size: const Size(390, 844)));
        await tester.pumpAndSettle();

        Injection.getIt<AppNavigator>().push<void>(AppRouteNames.auth);
        await tester.pumpAndSettle();

        expect(find.text('Get started'), findsOneWidget);
        expect(find.byIcon(Icons.close), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
        expect(find.text('Get started'), findsNothing);
        expect(find.text('Explore'), findsWidgets);
      },
    );

    testWidgets(
      'hides Continue as guest and shows Close button when opened with from target',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await initRouter(
          initialLocation: '${AppRoutes.auth}?from=%2Fbooking%2Fsummary',
        );
        await tester.pumpWidget(buildApp(size: const Size(390, 844)));
        await tester.pumpAndSettle();

        expect(find.text('Get started'), findsOneWidget);
        expect(find.text('Continue as guest'), findsNothing);
        expect(find.byIcon(Icons.close), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
        expect(
          router.routeInformationProvider.value.uri.path,
          AppRoutes.explore,
        );
      },
    );
  });
}
