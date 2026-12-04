import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/router/app_routes.dart';

/// Minimal skeleton placeholder for the Profile tab inside `AppShell`.
///
/// Provides a navigation button back to [AppRouteNames.auth] via
/// `context.appNavigator` for sign-out/sign-in.
class ProfileScreen extends StatelessWidget {
  /// Creates the placeholder [ProfileScreen].
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('Profile', style: context.textTheme.headlineMedium),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.appNavigator.go(AppRouteNames.auth),
              child: const Text('Sign Out'),
            ),
          ],
        ),
      ),
    );
  }
}
