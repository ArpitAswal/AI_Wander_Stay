import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';

/// Minimal skeleton placeholder for the Saved tab inside `AppShell`.
class SavedScreen extends StatelessWidget {
  /// Creates the placeholder [SavedScreen].
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    return Scaffold(
      body: Center(
        child: Text(l10n.navSaved, style: context.textTheme.headlineMedium),
      ),
    );
  }
}
