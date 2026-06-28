// ================================================================
// THE GOROUTER INSTANCE
// ================================================================
// This is a top-level variable (not inside a class) so it can be
// accessed directly in main.dart as: routerConfig: router
//
// GoRouter is declared as 'final' because the router itself is
// created once and never reassigned — only its routes update the UI.
// ================================================================

/// The application's GoRouter instance.
///
/// Import this in main.dart and pass it to MaterialApp.router(routerConfig: router).
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/features/splash/presentation/splash_screen.dart';

import '../../../features/home/presentation/home_screen.dart';

const splashRoute = '/';
const splashRouteName = 'splash_screen';
const homeRoute = '/home';
const homeRouteName = 'home_screen';

final GoRouter router = GoRouter(
  // ── initialLocation ──────────────────────────────────────────
  // The URL path the app starts on.
  // '/' maps to ConceptsOverviewScreen (the hub/home screen).
  // ─────────────────────────────────────────────────────────────
  initialLocation: '/',

  // ── debugLogDiagnostics ──────────────────────────────────────
  // When true, GoRouter prints every navigation event to the console.
  // Very useful during development to see URL changes.
  // Set to false (or remove) for production builds.
  // ─────────────────────────────────────────────────────────────
  debugLogDiagnostics: true,

  // ── errorBuilder ─────────────────────────────────────────────
  // Called when a user navigates to a URL that has no matching GoRoute.
  // This provides a graceful "404" experience instead of a crash.
  // ─────────────────────────────────────────────────────────────
  errorBuilder: (context, state) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              '404 — No route for:\n${state.uri}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  },
  routes: <RouteBase>[
    // ============================================================
    // GoRoute(...): This is the core class for defining a route. Each GoRoute object represents a distinct path in your application.
    // path: '/': The path property defines the URL path for this route. In this case, / represents the root or home screen of the application.
    // builder: (context, state) => const SplashScreen(): The builder property is a function that returns the widget to be displayed when this route is active. context provides the build context, and state gives access to route-specific information like parameters.
    // ============================================================
    GoRoute(
      path: splashRoute,
      // 'name' allows navigating with context.goNamed('home').
      name: splashRouteName,
      builder: (BuildContext context, GoRouterState state) {
        return const SplashScreen();
      },
    ),
    GoRoute(path: homeRoute,
        name: homeRouteName,
        builder: (context, state) => const HomeScreen()),
    // ... more routes
  ],
);