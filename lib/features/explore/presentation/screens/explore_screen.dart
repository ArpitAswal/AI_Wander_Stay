import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// Minimal skeleton placeholder for the Explore tab inside `AppShell`.
class ExploreScreen extends StatelessWidget {
  /// Creates the placeholder [ExploreScreen].
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Explore', style: context.textTheme.headlineMedium),
      ),
    );
  }
}
