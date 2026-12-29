import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/enums/navigation_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_deep_link.dart';
import 'package:wanderstay/core/router/app_navigation_observer.dart';
import 'package:wanderstay/core/router/app_route_guard.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/app_shell.dart';
import 'package:wanderstay/core/router/deep_link_coordinator.dart';
import 'package:wanderstay/core/router/session_refresh_listenable.dart';
import 'package:wanderstay/core/router/transitions/app_navigation_options.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/core/router/transitions/app_transition_page_builder.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/features/auth/presentation/screens/auth_screen.dart';
import 'package:wanderstay/features/auth/presentation/screens/email_verification_screen.dart';
import 'package:wanderstay/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:wanderstay/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:wanderstay/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/booking/domain/entities/checkout_models.dart';
import 'package:wanderstay/features/booking/presentation/screens/booking_payment_screen.dart';
import 'package:wanderstay/features/booking/presentation/screens/checkout_screen.dart';
import 'package:wanderstay/features/booking/presentation/screens/trips_screen.dart';
import 'package:wanderstay/features/cart/presentation/screens/cart_screen.dart';
import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';
import 'package:wanderstay/features/checkin_profile/presentation/screens/checkin_profile_form_screen.dart';
import 'package:wanderstay/features/checkin_profile/presentation/screens/checkin_profiles_screen.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/presentation/screens/explore_destinations_screen.dart';
import 'package:wanderstay/features/explore/presentation/screens/explore_screen.dart';
import 'package:wanderstay/features/explore/presentation/screens/explore_search_screen.dart';
import 'package:wanderstay/features/explore/presentation/screens/explore_section_screen.dart';
import 'package:wanderstay/features/legal/presentation/screens/legal_document_screen.dart';
import 'package:wanderstay/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:wanderstay/features/profile/presentation/screens/profile_screen.dart';
import 'package:wanderstay/features/saved/presentation/screens/saved_screen.dart';
import 'package:wanderstay/features/splash/presentation/screens/splash_screen.dart';
import 'package:wanderstay/features/stay_detail/presentation/screens/listing_detail_screen.dart';

/// Declarative [GoRouter] factory for WanderStay.
///
/// Built via [AppRouter.create] and registered in `Injection` (`get_it`) so
/// dependencies (`PreferencesService`, `SessionCubit`) can be injected cleanly
/// and tests can construct isolated router instances.
abstract final class AppRouter {
  /// Creates a configured [GoRouter] instance guarded by [AppRouteGuard] and
  /// refreshed automatically on [SessionCubit] tier/user transitions.
  static GoRouter create({
    required PreferencesService preferencesService,
    required SessionCubit sessionCubit,
    DeepLinkCoordinator? deepLinkCoordinator,
    GlobalKey<NavigatorState>? navigatorKey,
    GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey,
    String initialLocation = AppRoutes.splash,
  }) {
    final GlobalKey<NavigatorState> rootNavigatorKey =
        navigatorKey ?? GlobalKey<NavigatorState>(debugLabel: 'rootNavigator');
    final AppRouteGuard guard = AppRouteGuard(
      preferencesService: preferencesService,
      sessionCubit: sessionCubit,
    );
    final SessionRefreshListenable refreshListenable =
        SessionRefreshListenable(sessionCubit);

    late final GoRouter router;
    router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: initialLocation,
      refreshListenable: refreshListenable,
      redirect: (BuildContext context, GoRouterState state) {
        final RouteMatchList current =
            router.routerDelegate.currentConfiguration;
        final bool isRefreshingCurrentStack =
            current.matches.isNotEmpty && state.uri == current.uri;
        final RouteMatchBase? topMatch =
            isRefreshingCurrentStack ? current.matches.last : null;
        final String effectiveLocation =
            topMatch?.matchedLocation ?? state.matchedLocation;
        final Uri effectiveUri =
            topMatch is ImperativeRouteMatch ? topMatch.matches.uri : state.uri;
        final Uri normalizedUri =
            AppDeepLink.normalizeIncomingUri(effectiveUri);

        // Defer incoming cold-start or pre-splash deep links until SplashScreen
        // finishes so the splash transition isn't skipped and the URI isn't
        // overwritten by `/`.
        final bool isInitialColdStart =
            current.matches.isEmpty && initialLocation == AppRoutes.splash;
        if (deepLinkCoordinator != null &&
            !deepLinkCoordinator.isSplashCompleted &&
            (isInitialColdStart || effectiveUri.hasScheme) &&
            normalizedUri.path != AppRoutes.splash &&
            normalizedUri.path != AppRoutes.root) {
          deepLinkCoordinator.captureIfPending(normalizedUri);
          return AppRoutes.splash;
        }

        // Normalize warm-start external App Link / Universal Link / custom-scheme
        // URIs into internal GoRouter locations cleanly.
        if (effectiveUri.hasScheme) {
          return normalizedUri.toString();
        }

        final String? target = guard.evaluate(
          matchedLocation: effectiveLocation,
          fullUri: normalizedUri,
        );

        // When refreshing an imperative auth/verify route pushed over the exact
        // same destination URI (e.g. /profile -> push(/auth?from=/profile) ->
        // redirect '/profile'), GoRouter ignores `topLocation == prevLocation`
        // and leaves the imperative route on top. Pop those imperative entries
        // cleanly once on the next microtask.
        if (topMatch is ImperativeRouteMatch &&
            target != null &&
            target == state.uri.toString()) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            while (router.canPop()) {
              final RouteMatchList latest =
                  router.routerDelegate.currentConfiguration;
              if (latest.matches.isEmpty) break;
              final RouteMatchBase top = latest.matches.last;
              if (top is! ImperativeRouteMatch) break;
              final String? nextTarget = guard.evaluate(
                matchedLocation: top.matchedLocation,
                fullUri: top.matches.uri,
              );
              if (nextTarget != latest.uri.toString()) break;
              router.pop();
            }
          });
          return null;
        }

        return target;
      },
      observers: <NavigatorObserver>[AppNavigationObserver(scope: 'root')],
      errorBuilder: (BuildContext context, GoRouterState state) =>
          _RouteNotFoundRedirect(
        scaffoldMessengerKey: scaffoldMessengerKey,
      ),
      routes: <RouteBase>[
        GoRoute(
          name: AppRouteNames.root,
          path: AppRoutes.root,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: const SizedBox.shrink(),
            defaultTransition: const AppNoTransition(),
          ),
        ),
        GoRoute(
          name: AppRouteNames.splash,
          path: AppRoutes.splash,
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
            child: AuthScreen(
              redirectFrom: AppRoutes.validateRedirectTarget(
                state.uri.queryParameters[AppRoutes.fromQueryParam],
              ),
            ),
          ),
        ),
        GoRoute(
          name: AppRouteNames.signIn,
          path: AppRoutes.signIn,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: SignInScreen(
              initialEmail: AppNavigationOptions.payloadOf<String>(state),
              redirectFrom: AppRoutes.validateRedirectTarget(
                state.uri.queryParameters[AppRoutes.fromQueryParam],
              ),
            ),
            defaultTransition:
                const AppSlideTransition(AppSlideDirection.fromRight),
          ),
        ),
        GoRoute(
          name: AppRouteNames.forgotPassword,
          path: AppRoutes.forgotPassword,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: ForgotPasswordScreen(
              initialEmail: AppNavigationOptions.payloadOf<String>(state),
            ),
            defaultTransition:
                const AppSlideTransition(AppSlideDirection.fromRight),
          ),
        ),
        GoRoute(
          name: AppRouteNames.signUp,
          path: AppRoutes.signUp,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: SignUpScreen(
              redirectFrom: AppRoutes.validateRedirectTarget(
                state.uri.queryParameters[AppRoutes.fromQueryParam],
              ),
            ),
            defaultTransition:
                const AppSlideTransition(AppSlideDirection.fromRight),
          ),
        ),
        GoRoute(
          name: AppRouteNames.legal,
          path: AppRoutes.legal,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: LegalDocumentScreen(
              document: LegalDocument.fromRouteParam(
                state.pathParameters['document'],
              ),
            ),
            defaultTransition:
                const AppSlideTransition(AppSlideDirection.fromBottom),
          ),
        ),
        GoRoute(
          name: AppRouteNames.verifyEmail,
          path: AppRoutes.verifyEmail,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: EmailVerificationScreen(
              redirectFrom: AppRoutes.validateRedirectTarget(
                state.uri.queryParameters[AppRoutes.fromQueryParam],
              ),
            ),
            defaultTransition: const AppFadeTransition(),
          ),
        ),
        GoRoute(
          name: AppRouteNames.cart,
          path: AppRoutes.cart,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: const CartScreen(),
            defaultTransition:
                const AppSlideTransition(AppSlideDirection.fromRight),
          ),
          routes: <RouteBase>[
            GoRoute(
              name: AppRouteNames.cartCheckout,
              path: 'checkout',
              parentNavigatorKey: rootNavigatorKey,
              pageBuilder: (BuildContext context, GoRouterState state) {
                final CheckoutArgs? args =
                    AppNavigationOptions.payloadOf<CheckoutArgs>(state);
                return AppTransitionPageBuilder.build<void>(
                  state: state,
                  child: CheckoutScreen(
                    source: CheckoutSource.cart,
                    args: args,
                  ),
                  defaultTransition:
                      const AppSlideTransition(AppSlideDirection.fromRight),
                );
              },
            ),
          ],
        ),
        GoRoute(
          name: AppRouteNames.bookingPayment,
          path: AppRoutes.bookingPayment,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: BookingPaymentScreen(
              paymentArgs:
                  AppNavigationOptions.payloadOf<CheckoutPaymentArgs>(state),
            ),
            defaultTransition:
                const AppSlideTransition(AppSlideDirection.fromRight),
          ),
        ),
        GoRoute(
          name: AppRouteNames.trips,
          path: AppRoutes.trips,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: const TripsScreen(),
            defaultTransition:
                const AppSlideTransition(AppSlideDirection.fromRight),
          ),
        ),
        GoRoute(
          name: AppRouteNames.checkinProfiles,
          path: AppRoutes.checkinProfiles,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: const CheckinProfilesScreen(),
            defaultTransition:
                const AppSlideTransition(AppSlideDirection.fromRight),
          ),
          routes: <RouteBase>[
            GoRoute(
              name: AppRouteNames.checkinProfileForm,
              path: 'form',
              parentNavigatorKey: rootNavigatorKey,
              pageBuilder: (BuildContext context, GoRouterState state) =>
                  AppTransitionPageBuilder.build<void>(
                state: state,
                child: CheckinProfileFormScreen(
                  editingProfile:
                      AppNavigationOptions.payloadOf<CheckinProfile>(state),
                ),
                defaultTransition:
                    const AppSlideTransition(AppSlideDirection.fromBottom),
              ),
            ),
          ],
        ),
        GoRoute(
          name: AppRouteNames.exploreSearch,
          path: AppRoutes.exploreSearch,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: ExploreSearchScreen(
              args: AppNavigationOptions.payloadOf<ExploreSearchArgs>(state),
            ),
            defaultTransition:
                const AppSlideTransition(AppSlideDirection.fromBottom),
          ),
        ),
        GoRoute(
          name: AppRouteNames.exploreSection,
          path: AppRoutes.exploreSection,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: ExploreSectionScreen(
              sectionKey: state.pathParameters['key'] ?? '',
              args: AppNavigationOptions.payloadOf<ExploreRouteBlocArgs>(state),
            ),
            defaultTransition:
                const AppSlideTransition(AppSlideDirection.fromRight),
          ),
        ),
        GoRoute(
          name: AppRouteNames.exploreDestinations,
          path: AppRoutes.exploreDestinations,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              AppTransitionPageBuilder.build<void>(
            state: state,
            child: ExploreDestinationsScreen(
              args: AppNavigationOptions.payloadOf<ExploreRouteBlocArgs>(state),
            ),
            defaultTransition:
                const AppSlideTransition(AppSlideDirection.fromRight),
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
            child: BlocProvider<SessionCubit>.value(
              value: sessionCubit,
              child: AppShell(navigationShell: navigationShell),
            ),
            defaultTransition: const AppFadeTransition(),
          ),
          branches: <StatefulShellBranch>[
            StatefulShellBranch(
              observers: <NavigatorObserver>[
                AppNavigationObserver(scope: AppRouteNames.explore),
              ],
              routes: <RouteBase>[
                GoRoute(
                  name: AppRouteNames.explore,
                  path: AppRoutes.explore,
                  pageBuilder: (BuildContext context, GoRouterState state) =>
                      AppTransitionPageBuilder.build<void>(
                    state: state,
                    child: const ExploreScreen(),
                    defaultTransition: const AppNoTransition(),
                  ),
                  // Nest Stay Detail and Checkout under `/explore` (mounted on
                  // `rootNavigatorKey`) so post-auth redirects rebuild `[explore,
                  // detail, checkout]` declaratively.
                  routes: <RouteBase>[
                    GoRoute(
                      name: AppRouteNames.listingDetail,
                      path: 'listing/:id',
                      parentNavigatorKey: rootNavigatorKey,
                      pageBuilder: (BuildContext context, GoRouterState state) {
                        final ListingDetailArgs? args =
                            AppNavigationOptions.payloadOf<ListingDetailArgs>(
                          state,
                        );
                        final StayDeepLinkParams? deepLink =
                            AppDeepLink.parseStayUri(state.uri);
                        return AppTransitionPageBuilder.build<void>(
                          state: state,
                          child: ListingDetailScreen(
                            stayId: state.pathParameters['id'] ??
                                args?.stayId ??
                                deepLink?.stayId ??
                                '',
                            listing: args?.listing,
                            arrivalDate:
                                args?.arrivalDate ?? deepLink?.arrivalDate,
                            departureDate:
                                args?.departureDate ?? deepLink?.departureDate,
                            adults: args?.adults ?? deepLink?.adults ?? 1,
                            roomQty: args?.roomQty ?? deepLink?.roomQty ?? 1,
                            heroTag: args?.heroTag,
                          ),
                          defaultTransition: const AppFadeTransition(
                            duration: Duration(
                              milliseconds:
                                  AppConstants.detailHeroTransitionDurationMs,
                            ),
                            curve: Curves.easeInOutCubic,
                          ),
                        );
                      },
                      routes: <RouteBase>[
                        GoRoute(
                          name: AppRouteNames.stayCheckout,
                          path: 'checkout',
                          parentNavigatorKey: rootNavigatorKey,
                          pageBuilder: (
                            BuildContext context,
                            GoRouterState state,
                          ) {
                            final CheckoutArgs? args =
                                AppNavigationOptions.payloadOf<CheckoutArgs>(
                              state,
                            );
                            final Map<String, String> qp =
                                state.uri.queryParameters;
                            return AppTransitionPageBuilder.build<void>(
                              state: state,
                              child: CheckoutScreen(
                                source: CheckoutSource.detail,
                                stayId: state.pathParameters['id'] ??
                                    args?.stayId ??
                                    '',
                                arrivalDate: args?.arrivalDate ??
                                    DateTime.tryParse(qp['arrival'] ?? ''),
                                departureDate: args?.departureDate ??
                                    DateTime.tryParse(qp['departure'] ?? ''),
                                adults: args?.adults ??
                                    (int.tryParse(qp['adults'] ?? '') ?? 1),
                                roomQty: args?.roomQty ??
                                    (int.tryParse(qp['roomQty'] ?? '') ?? 1),
                                args: args,
                              ),
                              defaultTransition: const AppSlideTransition(
                                AppSlideDirection.fromRight,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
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
    return router;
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
      final String message =
          AppLocalization.of(context).routeNotFoundRedirected;
      context.appNavigator.go(
        AppRouteNames.explore,
        transition: const AppFadeTransition(),
      );
      widget.scaffoldMessengerKey?.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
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
