import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';

/// Minimal skeleton placeholder for the Explore tab inside `AppShell`.
class ExploreScreen extends StatelessWidget {
  /// Creates the placeholder [ExploreScreen].
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    return Scaffold(
      body: Center(
        child: Text(l10n.navExplore, style: context.textTheme.headlineMedium),
      ),
    );
  }
}
