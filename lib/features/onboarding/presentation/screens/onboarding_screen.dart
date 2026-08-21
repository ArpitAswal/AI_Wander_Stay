import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_overboard/flutter_overboard.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

import '../../../../core/extensions/app_strings.dart';
import '../../../../core/routing/app_routes/route_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/onboarding_page.dart';
import '../cubit/onboarding_cubit.dart';
import '../cubit/onboarding_state.dart';

/// The Onboarding screen — the View layer of the MVVM architecture for this
/// feature.
///
/// Responsibilities:
/// - Purely declarative: it renders UI based on [OnboardingState] and never
///   contains business logic, API calls, or direct data access.
/// - Listens to [OnboardingCubit] via [BlocBuilder] and rebuilds only when the
///   state changes (no `setState` anywhere).
/// - Maps [OnboardingPage] domain entities → flutter_overboard [PageModel]
///   instances at build time, resolving localization keys to translated strings
///   via `context.strings[page.titleKey]`.
/// - Navigates to the home route via GoRouter on skip/finish.
///
/// State is provided by [BlocProvider<OnboardingCubit>] in the route builder.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // BlocBuilder subscribes to OnboardingCubit's state stream.
    // The widget tree is rebuilt only when a new, distinct state is emitted
    // (Equatable ensures state equality is correctly evaluated).
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, state) {
        // ── Loading / Initial ─────────────────────────────────────────────
        // Show a centered spinner while pages are being fetched.
        // Both Initial and Loading share the same loading UI because the
        // transition between them is near-instant for static data.
        if (state is OnboardingLoading || state is OnboardingInitial) {
          return const Scaffold(
            body: Center(
              // CircularProgressIndicator uses the theme's primary color
              // automatically — no hardcoded color needed here.
              child: CircularProgressIndicator(),
            ),
          );
        }

        // ── Failure ───────────────────────────────────────────────────────
        // Display the user-friendly error message emitted by the Cubit.
        // Raw exception text never reaches this point.
        if (state is OnboardingFailure) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  // The failure message is already user-friendly — set in
                  // the Cubit's catch block, never a raw exception.toString().
                  state.message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
          );
        }

        // ── Loaded ────────────────────────────────────────────────────────
        // Map domain entities → flutter_overboard PageModel instances.
        if (state is OnboardingLoaded) {
          // Build the PageModel list for flutter_overboard.
          // Mapping happens here (in the View) because:
          //  1. flutter_overboard.PageModel requires resolved strings, which
          //     need BuildContext for locale resolution.
          //  2. The Cubit must remain BuildContext-free.
          // This is the correct MVVM boundary: domain → View mapping.
          final pageModels = _buildPageModels(context, state.pages);

          return Scaffold(
            // Remove the default Scaffold background so flutter_overboard's
            // full-bleed circular colour reveal is not clipped.
            backgroundColor: Colors.transparent,
            body: OverBoard(
              // The resolved PageModel list drives the slide content.
              pages: pageModels,

              // Show the dot-pagination bullets at the bottom of each slide.
              showBullets: true,

              // ── Localised button labels ─────────────────────────────────
              // Resolved through context.strings — switches language live
              // when LocalizationCubit triggers a rebuild of the widget tree.
              skipText: context.strings.onboardingSkip,
              nextText: context.strings.onboardingNext,
              finishText: context.strings.onboardingGetStarted,

              // ── Navigation callbacks ────────────────────────────────────
              // Both skip and finish lead to the same destination (home).
              // GoRouter `context.go` replaces the current route so the user
              // cannot navigate back to onboarding via the back button.

              /// Called when the user taps the "Skip" button on any slide.
              skipCallback: () {
                debugPrint(
                  '[OnboardingScreen] skip tapped — navigating to login',
                );
                _onOnboardingCompleted(context);
              },

              /// Called when the user taps the CTA button on the final slide.
              finishCallback: () {
                debugPrint(
                  '[OnboardingScreen] finish tapped — navigating to login',
                );
                _onOnboardingCompleted(context);
              },

              // Customize button color
              buttonColor: AppColors.neutral,

              // Customize active bullet color
              activeBulletColor: (context.isDark)
                  ? AppColors.onPrimaryDark
                  : AppColors.onPrimaryLight,

              // 	Customize inactive bullet color
              inactiveBulletColor: (context.isDark)
                  ? AppColors.primaryDark
                  : AppColors.primaryLight,
            ),
          );
        }

        // ── Fallback ──────────────────────────────────────────────────────
        // Should never be reached with the current state hierarchy, but
        // returning SizedBox.shrink() avoids an unhandled-state crash and
        // satisfies the Dart exhaustive-return requirement.
        return const SizedBox.shrink();
      },
    );
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  /// Maps a list of [OnboardingPage] domain entities into the [PageModel]
  /// instances expected by flutter_overboard's [OverBoard] widget.
  ///
  /// Why a separate helper:
  /// - Keeps the `build` method focused on state-switching logic.
  /// - Isolates the domain-to-library mapping so it is easy to update if
  ///   flutter_overboard's [PageModel] API changes in a future package version.
  ///
  /// [context] is required here (not in the Cubit) because localisation key
  /// resolution via `context.strings[key]` needs the active [BuildContext].
  List<PageModel> _buildPageModels(
    BuildContext context,
    List<OnboardingPage> pages,
  ) {
    return pages.map((OnboardingPage page) {
      return PageModel(
        // Background colour for this slide's circular reveal animation.
        // Sourced from AppColors constants stored in the domain entity.
        color: page.slideColor,

        // Change color of title text
        titleColor: page.titleColor,

        // Change color of body text
        bodyColor: page.bodyColor,

        // Hero image asset path — from AppAssets constants (never hardcoded).
        imageAssetPath: page.imagePath,

        // Resolve the localization key to the active-locale translated string.
        // The `[]` operator on AppStrings calls key.getString(context) internally.
        title: context.strings[page.titleKey],
        body: context.strings[page.bodyKey],

        // Enable the built-in flutter_overboard entrance animation for the image.
        doAnimateImage: page.doAnimate,
      );
    }).toList();
  }

  /// onboarding complete handler
  void _onOnboardingCompleted(BuildContext context) async {
    // 1. Call the Cubit to handle logic
    await context.read<OnboardingCubit>().completeOnboarding();

    // 2. Route back to Splash so bootstrap can trigger the native permission
    //    dialog and seed the default Booking.com query before Home loads.
    if (context.mounted) {
      context.go(splashRoute);
    }

    debugPrint('[OnboardingScreen] onboarding complete');
  }
}
