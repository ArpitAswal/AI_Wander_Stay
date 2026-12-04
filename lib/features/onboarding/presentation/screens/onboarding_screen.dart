import 'package:flutter/material.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';

/// Minimal skeleton placeholder for the onboarding flow.
///
/// Marks onboarding as completed in [PreferencesService] and navigates to
/// [AppRouteNames.auth] via `context.appNavigator`.
class OnboardingScreen extends StatelessWidget {
  /// Creates the placeholder [OnboardingScreen].
  const OnboardingScreen({super.key});

  Future<void> _completeOnboarding(BuildContext context) async {
    await Injection.getIt<PreferencesService>().setOnboardingCompleted(true);
    if (context.mounted) {
      context.appNavigator.go(
        AppRouteNames.auth,
        transition: const AppFadeTransition(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('Onboarding', style: context.textTheme.headlineMedium),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _completeOnboarding(context),
              child: const Text('Get Started'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _completeOnboarding(context),
              child: const Text('Skip'),
            ),
          ],
        ),
      ),
    );
  }
}
