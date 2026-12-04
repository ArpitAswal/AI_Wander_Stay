import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';

/// Minimal skeleton placeholder for the authentication gate.
///
/// Allows browsing as a guest by popping back if pushed, or routing to
/// [AppRouteNames.explore] via `context.appNavigator`.
class AuthScreen extends StatelessWidget {
  /// Creates the placeholder [AuthScreen].
  const AuthScreen({super.key});

  void _continueAsGuest(BuildContext context) {
    if (context.appNavigator.canPop) {
      context.appNavigator.pop();
    } else {
      context.appNavigator.go(
        AppRouteNames.explore,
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
            Text('Auth', style: context.textTheme.headlineMedium),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _continueAsGuest(context),
              child: const Text('Continue as Guest'),
            ),
          ],
        ),
      ),
    );
  }
}
