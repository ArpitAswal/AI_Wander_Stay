import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// Minimal skeleton placeholder for the Saved tab inside `AppShell`.
class SavedScreen extends StatelessWidget {
  /// Creates the placeholder [SavedScreen].
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Saved', style: context.textTheme.headlineMedium),
      ),
    );
  }
}
