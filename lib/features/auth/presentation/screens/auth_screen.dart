import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/router/app_routes.dart';

/// Minimal skeleton placeholder for the authentication gate.
///
/// Allows browsing as a guest by returning to the previous route if pushed, or
/// routing to [AppRoutes.explore] otherwise.
class AuthScreen extends StatelessWidget {
  /// Creates the placeholder [AuthScreen].
  const AuthScreen({super.key});

  void _continueAsGuest(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.explore);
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
