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
/// Navigate in presentation: `context.go(homeRoute)` — never Navigator.push.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/features/home/domain/repositories/hotel_search_repository.dart';
import 'package:wander_stay/features/home/presentation/cubit/hotel_stays_cubit.dart';

import 'package:wander_stay/features/splash/presentation/screens/splash_screen.dart';

import 'package:wander_stay/core/services/device_location_service.dart';
import '../../../features/auth/domain/repositories/auth_repository.dart';
import '../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../features/auth/presentation/screens/auth_email_verify.dart';
import '../../../features/auth/presentation/screens/auth_forgot_password.dart';
import '../../../features/auth/presentation/screens/auth_sign_in.dart';
import '../../../features/auth/presentation/screens/auth_sign_up.dart';
import '../../../features/categories/presentation/screens/category_screen.dart';
import '../../../features/history/presentation/screens/history_screen.dart';
import '../../../features/home/presentation/cubit/destination_cubit.dart';
import '../../../features/home/domain/repositories/hotel_destination_repository.dart';
import '../../../features/home/presentation/screens/hotel_destination_stays_screen.dart';
import '../../../features/home/presentation/screens/hotel_destinations_screen.dart';
import '../../../features/map/presentation/screens/map_screen.dart';
import '../../../features/onboarding/data/repositoryImpl/onboarding_repository_impl.dart';
import '../../../features/onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../../features/profile/presentation/screens/profile_screen.dart';
import '../../services/storage_service.dart';
import '../../enums/app_enums.dart';
import '../../constants/app_durations.dart';
import 'navigation_shell.dart';

// ── Route path constants ──────────────────────────────────────────────────────
// Path strings are declared as top-level constants so they are accessible from
// any file that needs to trigger navigation (e.g. SplashScreen, OnboardingScreen).
// Using named constants eliminates the risk of a typo in a string literal causing
// a silent navigation failure at runtime.

/// Root path that maps to the SplashScreen.
const String splashRoute = '/';

/// Named identifier for the splash route — used with context.goNamed().
const String splashRouteName = 'SplashScreen';

/// Path for the Onboarding screen — shown to new users after the splash.
const String onboardingRoute = '/onboarding';

/// Named identifier for the onboarding route.
const String onboardingRouteName = 'OnboardingScreen';

/// Path for the Home/Discovery screen — the post-onboarding destination.
const String homeRoute = '/home';

/// Named identifier for the home route.
const String homeRouteName = 'HomeScreen';

/// Path for the Hotel Destination screen.
const String hotelDestinationRoute = '/hotel_destination';

/// Named identifier for the hotel destination route.
const String hotelDestinationRouteName = 'HotelDestinationScreen';

/// Path for the Login screen — shown to new users after the splash.
const String signInRoute = '/sign_in';

/// Named identifier for the login route.
const String signInRouteName = 'SignInScreen';

/// Path for the SignUp screen - shown to new users after the splash.
const String signUpRoute = '/sign_up';

/// Named identifier for the sign up route.
const String signUpRouteName = 'SignUpScreen';

/// Path for the ForgotPassword screen - shown to new users after the splash.
const String forgotRoute = '/forgot';

/// Named identifier for the forgot password route.
const String forgotRouteName = 'ForgotScreen';

/// Path for the EmailVerify screen - shown to new users after the splash.
const String verifyEmailRoute = '/verify_email';

/// Named identifier for the email verify route.
const String verifyEmailRouteName = 'VerifyEmailScreen';

/// Path for the Categories screen — shown to new users after the splash.
const String categoriesRoute = '/categories';

/// Named identifier for the categories route.
const String categoriesRouteName = 'CategoriesScreen';

/// Path for the Map screen — shown to new users after the splash.
const String mapRoute = '/map';

/// Named identifier for the map route.
const String mapRouteName = 'MapScreen';

/// Path for the History screen — shown to new users after the splash.
const String historyRoute = '/history';

/// Named identifier for the history route.
const String historyRouteName = 'HistoryScreen';

/// Path for the Profile screen — shown to new users after the splash.
const String profileRoute = '/profile';

/// Named identifier for the profile route.
const String profileRouteName = 'ProfileScreen';

// Page Transition Helper
CustomTransitionPage buildPageTransition<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
  AppTransitionType type = AppTransitionType.fade,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: AppDurations.navFade,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      switch (type) {
        case AppTransitionType.fade:
          return FadeTransition(opacity: animation, child: child);
        case AppTransitionType.slideRightToLeft:
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: animation.drive(
                Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).chain(CurveTween(curve: Curves.easeInOut)),
              ),
              child: child,
            ),
          );
        case AppTransitionType.slideLeftToRight:
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: animation.drive(
                Tween<Offset>(
                  begin: const Offset(-1.0, 0.0),
                  end: Offset.zero,
                ).chain(CurveTween(curve: Curves.easeInOut)),
              ),
              child: child,
            ),
          );
        case AppTransitionType.slideBottomToTop:
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: animation.drive(
                Tween<Offset>(
                  begin: const Offset(0.0, 1.0),
                  end: Offset.zero,
                ).chain(CurveTween(curve: Curves.easeInOut)),
              ),
              child: child,
            ),
          );
      }
    },
  );
}

// ── GoRouter instance ─────────────────────────────────────────────────────────

final GoRouter router = GoRouter(
  // ── Initial location ──────────────────────────────────────────────────────
  // App always starts at the splash route; the splash screen handles all
  // startup logic (remove native splash, delay, then navigate to onboarding).
  initialLocation: splashRoute,

  // ── Root-level Navigation Logger ──────────────────────────────────────────
  // Intercepts navigation events globally to print uniform terminal logs.
  redirect: (BuildContext context, GoRouterState state) {
    final path = state.uri.path;
    String screenName = '';

    if (path == signUpRoute) {
      screenName = signUpRouteName;
    } else if (path == forgotRoute) {
      screenName = forgotRouteName;
    } else if (path == signInRoute) {
      screenName = signInRouteName;
    } else if (path == verifyEmailRoute) {
      screenName = verifyEmailRouteName;
    } else if (path == onboardingRoute) {
      screenName = onboardingRouteName;
    } else if (path == homeRoute) {
      screenName = homeRouteName;
    } else if (path == splashRoute) {
      screenName = splashRouteName;
    } else if (path == categoriesRoute) {
      screenName = categoriesRouteName;
    } else if (path == mapRoute) {
      screenName = mapRouteName;
    } else if (path == historyRoute) {
      screenName = historyRouteName;
    } else if (path == profileRoute) {
      screenName = profileRouteName;
    } else if (path == hotelDestinationRoute) {
      screenName = hotelDestinationRouteName;
    }

    debugPrint('[Router Navigator] 🚀 Navigating to $screenName ($path)');
    return null;
  },

  // ── Debug diagnostics ─────────────────────────────────────────────────────
  // Prints every navigation event to the console during development.
  // Remove or set to false before submitting a production build.
  debugLogDiagnostics: false,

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
              child: const Text('Re Route'),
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
      pageBuilder: (BuildContext context, GoRouterState state) {
        // No BlocProvider wrapper needed — SplashScreen is stateless and
        // does not rely on any feature-specific Cubit.
        return buildPageTransition(
          context: context,
          state: state,
          child: SplashScreen(),
        );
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
          create: (_) => OnboardingCubit(
            OnboardingRepositoryImpl(),
            context.read<LocalStorageService>(),
          )..loadPages(),
          child: const OnboardingScreen(),
        );
      },
    ),

    // - Auth route ───────────────────────────────────────────────────────────
    GoRoute(
      path: signInRoute,
      name: signInRouteName,
      builder: (context, state) => BlocProvider(
        create: (_) => AuthBloc(authRepository: context.read<AuthRepository>()),
        child: const AuthSignInScreen(),
      ),
    ),

    GoRoute(
      path: signUpRoute,
      name: signUpRouteName,
      builder: (context, state) => BlocProvider(
        create: (_) => AuthBloc(authRepository: context.read<AuthRepository>()),
        child: const AuthSignUpScreen(),
      ),
    ),

    GoRoute(
      path: forgotRoute,
      name: forgotRouteName,
      builder: (context, state) => BlocProvider(
        create: (_) => AuthBloc(authRepository: context.read<AuthRepository>()),
        child: const AuthForgotPasswordScreen(),
      ),
    ),

    GoRoute(
      path: verifyEmailRoute,
      name: verifyEmailRouteName,
      builder: (context, state) => BlocProvider(
        create: (_) => AuthBloc(authRepository: context.read<AuthRepository>()),
        child: AuthEmailVerifyScreen(
          email: state.uri.queryParameters['email'],
          fromAuth: state.uri.queryParameters['fromAuth'] == 'true',
        ),
      ),
    ),

    GoRoute(
      path: hotelDestinationRoute,
      name: hotelDestinationRouteName,
      pageBuilder: (context, state) => buildPageTransition(
        context: context,
        state: state,
        child: BlocProvider(
          create: (_) => HotelStaysCubit(
            repository: context.read<HotelSearchRepository>(),
          ),
          child: HotelDestinationStaysScreen(
            destId: state.uri.queryParameters['dest_id'] ?? '1',
            searchType: state.uri.queryParameters['search_type'] ?? 'hotel',
          ),
        ),
      ),
    ),

    StatefulShellRoute(
      builder: (context, state, navigationShell) {
        return MainNavigationShell(navigationShell: navigationShell);
      },
      navigatorContainerBuilder: (context, navigationShell, children) {
        // Enforce selective transitions per branch/tab index.
        // Tapping different tabs triggers the unique animation assigned to it below.
        return AnimatedBranchContainer(
          currentIndex: navigationShell.currentIndex,
          transitions: const [
            AppTransitionType
                .slideRightToLeft, // Tab 0 (Home): Cross-fade transition
            AppTransitionType
                .slideRightToLeft, // Tab 1 (Categories): Full slide from right
            AppTransitionType
                .slideRightToLeft, // Tab 2 (Map): Full slide from left
            AppTransitionType
                .slideRightToLeft, // Tab 3 (History): Full slide from bottom
            AppTransitionType
                .slideRightToLeft, // Tab 4 (Profile): Cross-fade transition
          ],
          children: children,
        );
      },
      branches: [
        // Branch 0: Home (Removed AuthBloc wrapper per plan)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: homeRoute,
              builder: (context, state) => BlocProvider(
                create: (context) {
                  final cubit = HomeDestinationCubit(
                    homeRepository: context
                        .read<HomeHotelDestinationRepository>(),
                    storageService: context.read<LocalStorageService>(),
                    locationService: context.read<DeviceLocationService>(),
                  );
                  cubit.locationServiceEnable();
                  return cubit;
                },
                child: const HomeScreen(),
              ),
            ),
          ],
        ),
        // Branch 1: Categories[cite: 2]
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: categoriesRoute,
              builder: (context, state) => const CategoriesScreen(),
            ),
          ],
        ),
        // Branch 2: Map[cite: 2]
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: mapRoute,
              builder: (context, state) => const MapScreen(),
            ),
          ],
        ),
        // Branch 3: History[cite: 2]
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: historyRoute,
              builder: (context, state) => const HistoryScreen(),
            ),
          ],
        ),
        // Branch 4: Profile[cite: 2]
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: profileRoute,
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// A stateful container that wraps nested shell branch navigators in a Stack,
/// allowing selective custom transition animations to be applied per branch index.
///
/// Under Clean Architecture, this keeps the branch state alive (preserving scroll positions
/// and child stacks) while enabling different animation styles (fades, slides) dynamically.
class AnimatedBranchContainer extends StatefulWidget {
  /// The active branch index.
  final int currentIndex;

  /// The list of branch navigator widgets.
  final List<Widget> children;

  /// The list of transition types to apply, matching branch index 1-to-1.
  final List<AppTransitionType> transitions;

  /// Default constructor for AnimatedBranchContainer.
  const AnimatedBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
    required this.transitions,
  });

  @override
  State<AnimatedBranchContainer> createState() =>
      _AnimatedBranchContainerState();
}

class _AnimatedBranchContainerState extends State<AnimatedBranchContainer>
    with TickerProviderStateMixin {
  /// List of controllers driving transitions for each tab branch independently.
  late List<AnimationController> _controllers;

  @override
  void initState() {
    super.initState();

    // Create an independent controller for each tab so they can animate concurrently
    // (i.e. old tab reversing while new tab forwards).
    _controllers = List.generate(widget.children.length, (index) {
      return AnimationController(
        vsync: this,
        duration: AppDurations.navFade, // Centralized pacing from AppDurations
      );
    });

    // Animate the initial active tab forward to execute entry transition on app launch.
    _controllers[widget.currentIndex].forward();
  }

  @override
  void didUpdateWidget(AnimatedBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Trigger transition animation if the selected tab index changes.
    if (oldWidget.currentIndex != widget.currentIndex) {
      // 1. Animate out the old active tab (reverse to 0.0)
      _controllers[oldWidget.currentIndex].reverse();

      // 2. Animate in the new active tab (forward to 1.0)
      _controllers[widget.currentIndex].forward();
    }
  }

  @override
  void dispose() {
    // Dispose all controllers to prevent memory leaks.
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: widget.children.asMap().entries.map((entry) {
        final index = entry.key;
        final child = entry.value;
        final controller = _controllers[index];
        final transitionType = widget.transitions[index];

        // Resolve the specific animated transition wrapper based on selected transition type
        Widget animatedChild;
        switch (transitionType) {
          case AppTransitionType.fade:
            // Standard fade transition
            animatedChild = FadeTransition(opacity: controller, child: child);
            break;

          case AppTransitionType.slideRightToLeft:
            // Right to left slide combined with cross-fade
            animatedChild = FadeTransition(
              opacity: controller,
              child: SlideTransition(
                position: controller.drive(
                  Tween<Offset>(
                    begin: const Offset(
                      1.0,
                      0.0,
                    ), // Starts off-screen to the right
                    end: Offset.zero,
                  ).chain(CurveTween(curve: Curves.easeInOut)),
                ),
                child: child,
              ),
            );
            break;

          case AppTransitionType.slideLeftToRight:
            // Left to right slide combined with cross-fade
            animatedChild = FadeTransition(
              opacity: controller,
              child: SlideTransition(
                position: controller.drive(
                  Tween<Offset>(
                    begin: const Offset(
                      -1.0,
                      0.0,
                    ), // Starts off-screen to the left
                    end: Offset.zero,
                  ).chain(CurveTween(curve: Curves.easeInOut)),
                ),
                child: child,
              ),
            );
            break;

          case AppTransitionType.slideBottomToTop:
            // Bottom to top slide combined with cross-fade
            animatedChild = FadeTransition(
              opacity: controller,
              child: SlideTransition(
                position: controller.drive(
                  Tween<Offset>(
                    begin: const Offset(
                      0.0,
                      1.0,
                    ), // Starts off-screen at the bottom
                    end: Offset.zero,
                  ).chain(CurveTween(curve: Curves.easeInOut)),
                ),
                child: child,
              ),
            );
            break;
        }

        // TickerMode and IgnorePointer ensure that offstage branch stacks
        // do not consume GPU cycles or process gestures during idle state.
        return IgnorePointer(
          ignoring: index != widget.currentIndex,
          child: TickerMode(
            enabled: index == widget.currentIndex || controller.isAnimating,
            child: animatedChild,
          ),
        );
      }).toList(),
    );
  }
}
