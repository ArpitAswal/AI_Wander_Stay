import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/router/app_navigation_observer.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/app_shell.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/core/router/transitions/app_transition_page_builder.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/auth/presentation/screens/auth_screen.dart';
import 'package:wanderstay/features/explore/presentation/screens/explore_screen.dart';
import 'package:wanderstay/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:wanderstay/features/profile/presentation/screens/profile_screen.dart';
import 'package:wanderstay/features/saved/presentation/screens/saved_screen.dart';
import 'package:wanderstay/features/splash/presentation/screens/splash_screen.dart';

/// Declarative [GoRouter] factory for WanderStay.
///
/// Built via [AppRouter.create] and registered in `Injection` (`get_it`) so
/// dependencies (`PreferencesService`, and later `SessionCubit`) can be injected
/// cleanly and tests can construct isolated router instances.
///
/// Every route carries an explicit [AppRouteNames] identifier, renders via
/// [AppTransitionPageBuilder] for per-call transitions, and logs navigation
/// events to [AppNavigationObserver] on the root and branch navigators.
abstract final class AppRouter {
  /// Creates a configured [GoRouter] instance.
  static GoRouter create({
    required PreferencesService preferencesService,
    GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey,
    String initialLocation = AppRoutes.root,
  }) {
    final GlobalKey<NavigatorState> rootNavigatorKey =
        GlobalKey<NavigatorState>(debugLabel: 'rootNavigator');

    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: initialLocation,
      observers: <NavigatorObserver>[AppNavigationObserver(scope: 'root')],
      errorBuilder: (BuildContext context, GoRouterState state) =>
          _RouteNotFoundRedirect(
        scaffoldMessengerKey: scaffoldMessengerKey,
      ),
      routes: <RouteBase>[
        GoRoute(
          name: AppRouteNames.splash,
          path: AppRoutes.root,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: const SplashScreen(),
            defaultTransition: const AppNoTransition(),
          ),
        ),
        GoRoute(
          name: AppRouteNames.onboarding,
          path: AppRoutes.onboarding,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: const OnboardingScreen(),
            defaultTransition: const AppFadeTransition(),
          ),
        ),
        GoRoute(
          name: AppRouteNames.auth,
          path: AppRoutes.auth,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: const AuthScreen(),
          ),
        ),
        StatefulShellRoute.indexedStack(
          pageBuilder: (
            BuildContext context,
            GoRouterState state,
            StatefulNavigationShell navigationShell,
          ) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            name: AppRouteNames.shell,
            child: AppShell(navigationShell: navigationShell),
            defaultTransition: const AppFadeTransition(),
          ),
          branches: <StatefulShellBranch>[
            _shellBranch(
              name: AppRouteNames.explore,
              path: AppRoutes.explore,
              child: const ExploreScreen(),
            ),
            _shellBranch(
              name: AppRouteNames.saved,
              path: AppRoutes.saved,
              child: const SavedScreen(),
            ),
            _shellBranch(
              name: AppRouteNames.profile,
              path: AppRoutes.profile,
              child: const ProfileScreen(),
            ),
          ],
        ),
      ],
    );
  }

  /// Helper building a named [StatefulShellBranch] with its own scoped
  /// [AppNavigationObserver] and instant root page transition.
  static StatefulShellBranch _shellBranch({
    required String name,
    required String path,
    required Widget child,
  }) {
    return StatefulShellBranch(
      observers: <NavigatorObserver>[AppNavigationObserver(scope: name)],
      routes: <RouteBase>[
        GoRoute(
          name: name,
          path: path,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: child,
            defaultTransition: const AppNoTransition(),
          ),
        ),
      ],
    );
  }
}

/// Fallback screen rendered by `GoRouter.errorBuilder` for unknown or malformed
/// routes/deep links.
///
/// Schedules typed navigation to [AppRouteNames.explore] after build and shows
/// a `SnackBar` via [scaffoldMessengerKey].
class _RouteNotFoundRedirect extends StatefulWidget {
  const _RouteNotFoundRedirect({
    this.scaffoldMessengerKey,
  });

  final GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey;

  @override
  State<_RouteNotFoundRedirect> createState() => _RouteNotFoundRedirectState();
}

class _RouteNotFoundRedirectState extends State<_RouteNotFoundRedirect> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.appNavigator.go(
        AppRouteNames.explore,
        transition: const AppFadeTransition(),
      );
      widget.scaffoldMessengerKey?.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Page not found. Redirected to Explore.'),
          ),
        );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
