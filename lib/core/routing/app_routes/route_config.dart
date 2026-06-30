// ================================================================
// THE GOROUTER INSTANCE
// ================================================================
// GoRouter is declared as 'final' because the router itself is
// created once and never reassigned — only its routes update the UI.
// All route path strings and name constants are defined here as
// top-level constants (UPPER_SNAKE_CASE per agents.md §7) so they
// can be safely imported by any screen that needs to navigate.
// ================================================================

/// The application's GoRouter instance — the SOLE navigation mechanism.
///
/// Import this in main.dart: `routerConfig: router`
/// Navigate in screens: `context.go(homeRoute)` — never Navigator.push.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/features/splash/presentation/splash_screen.dart';

import '../../../features/home/presentation/home_screen.dart';
import '../../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../../features/onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../../features/onboarding/presentation/screens/onboarding_screen.dart';

// ── Route path constants ──────────────────────────────────────────────────────
// Path strings are declared as top-level constants so they are accessible from
// any file that needs to trigger navigation (e.g. SplashScreen, OnboardingScreen).
// Using named constants eliminates the risk of a typo in a string literal causing
// a silent navigation failure at runtime.

/// Root path that maps to the SplashScreen.
const String splashRoute = '/';

/// Named identifier for the splash route — used with context.goNamed().
const String splashRouteName = 'splash_screen';

/// Path for the Onboarding screen — shown to new users after the splash.
const String onboardingRoute = '/onboarding';

/// Named identifier for the onboarding route.
const String onboardingRouteName = 'onboarding_screen';

/// Path for the Home/Discovery screen — the post-onboarding destination.
const String homeRoute = '/home';

/// Named identifier for the home route.
const String homeRouteName = 'home_screen';

// ── GoRouter instance ─────────────────────────────────────────────────────────

final GoRouter router = GoRouter(
  // ── Initial location ──────────────────────────────────────────────────────
  // App always starts at the splash route; the splash screen handles all
  // startup logic (remove native splash, delay, then navigate to onboarding).
  initialLocation: splashRoute,

  // ── Debug diagnostics ─────────────────────────────────────────────────────
  // Prints every navigation event to the console during development.
  // Remove or set to false before submitting a production build.
  debugLogDiagnostics: true,

  // ── 404 error handler ─────────────────────────────────────────────────────
  // Shown when the user (or code) navigates to a URL with no matching GoRoute.
  // Prevents a hard crash and provides a recoverable user experience.
  errorBuilder: (context, state) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Error icon — color is intentionally direct here because this is
            // a framework-level fallback page, not a feature screen; it must
            // render even if the theme is partially broken.
            const Icon(Icons.error_outline, size: 80, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              '404 — No route for:\n${state.uri}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(splashRoute),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  },

  routes: <RouteBase>[
    // ── Splash route ─────────────────────────────────────────────────────────
    GoRoute(
      path: splashRoute,
      name: splashRouteName,
      builder: (BuildContext context, GoRouterState state) {
        // No BlocProvider wrapper needed — SplashScreen is stateless and
        // does not rely on any feature-specific Cubit.
        return const SplashScreen();
      },
    ),

    // ── Onboarding route ─────────────────────────────────────────────────────
    GoRoute(
      path: onboardingRoute,
      name: onboardingRouteName,
      builder: (BuildContext context, GoRouterState state) {
        // BlocProvider is scoped HERE — at the route level — not at the app
        // root. This satisfies architecture.md §4 (screen-level scope) and
        // ensures the Cubit is created fresh for each onboarding visit and
        // disposed automatically when the route is popped.
        //
        // The `..loadPages()` cascade calls loadPages() immediately after
        // construction, triggering the Loading → Loaded state transition
        // before the first frame is painted.
        return BlocProvider(
          create: (_) => OnboardingCubit(OnboardingRepositoryImpl())..loadPages(),
          child: const OnboardingScreen(),
        );
      },
    ),

    // ── Home route ────────────────────────────────────────────────────────────
    GoRoute(
      path: homeRoute,
      name: homeRouteName,
      builder: (BuildContext context, GoRouterState state) {
        // Placeholder — HomeScreen is built in a later phase.
        return const HomeScreen();
      },
    ),

    // ── Future routes ─────────────────────────────────────────────────────────
    // Auth, search, place-details, wishlist, booking, chat, settings, and
    // profile routes are added in their respective feature phases.
    // Stubs or redirects can be registered here as each phase lands.
  ],
);