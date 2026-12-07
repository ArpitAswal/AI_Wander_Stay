import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/router/app_routes.dart';

/// Minimal placeholder for the email sign-in screen (next Phase 2 brick).
class SignInScreen extends StatelessWidget {
  /// Creates the placeholder [SignInScreen].
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('Sign In', style: context.textTheme.headlineMedium),
            const SizedBox(height: AppConstants.sectionSpacing),
            TextButton(
              onPressed: () =>
                  context.appNavigator.pushReplacement(AppRouteNames.signUp),
              child: const Text('Create account'),
            ),
          ],
        ),
      ),
    );
  }
}
