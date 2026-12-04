import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/app_shell.dart';
import 'package:wanderstay/features/auth/presentation/screens/auth_screen.dart';
import 'package:wanderstay/features/explore/presentation/screens/explore_screen.dart';
import 'package:wanderstay/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:wanderstay/features/profile/presentation/screens/profile_screen.dart';
import 'package:wanderstay/features/saved/presentation/screens/saved_screen.dart';
import 'package:wanderstay/features/splash/presentation/screens/splash_screen.dart';

/// Declarative [GoRouter] configuration for WanderStay.
///
/// Starts at [AppRoutes.root] ([SplashScreen]), which routes after its display
/// timer to:
/// - [AppRoutes.onboarding] -> [AppRoutes.auth] -> [AppRoutes.explore] (first launch)
/// - [AppRoutes.explore] (returning guest)
///
/// Primary tabs (`Explore`, `Saved`, `Profile`) are hosted inside
/// [StatefulShellRoute.indexedStack] via [AppShell] so each tab retains its
/// state across switches.
abstract final class AppRouter {
  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'rootNavigator');

  /// Shared application router wired into `MaterialApp.router` in `lib/app.dart`.
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.root,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.root,
        builder: (BuildContext context, GoRouterState state) =>
            const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (BuildContext context, GoRouterState state) =>
            const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.auth,
        builder: (BuildContext context, GoRouterState state) =>
            const AuthScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.explore,
                builder: (BuildContext context, GoRouterState state) =>
                    const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.saved,
                builder: (BuildContext context, GoRouterState state) =>
                    const SavedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.profile,
                builder: (BuildContext context, GoRouterState state) =>
                    const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
