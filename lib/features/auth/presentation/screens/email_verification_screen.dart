import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';

/// Minimal placeholder for the email verification screen (implemented in a
/// subsequent Phase 2 brick).
class EmailVerificationScreen extends StatelessWidget {
  /// Creates the placeholder [EmailVerificationScreen].
  const EmailVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('Verify Email', style: context.textTheme.headlineMedium),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.appNavigator.go(
                AppRouteNames.explore,
                transition: const AppFadeTransition(),
              ),
              child: const Text('Continue browsing'),
            ),
          ],
        ),
      ),
    );
  }
}
