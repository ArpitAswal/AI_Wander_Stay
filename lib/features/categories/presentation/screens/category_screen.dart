import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/extensions/app_strings.dart';

/// Placeholder screen for listing Categories (under development).
///
/// Under Clean Architecture presentation guidelines, this screen uses localized
/// resources and central dimensions to render a standardized "Coming Soon" stub view,
/// preventing any duplication of Map screen contents.
class CategoriesScreen extends StatelessWidget {
  /// Default constructor for Categories screen.
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      appBar: AppBar(title: Text(strings.categories)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.category_outlined, 
              size: AppDimens.iconSizePlaceholder, 
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: AppDimens.spacingMedium),
            Text(
              strings.comingSoon,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppDimens.spacingSmall),
            Text(
              strings.notAvailableMessage, 
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}