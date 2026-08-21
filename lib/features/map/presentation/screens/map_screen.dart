import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/extensions/app_strings.dart';


/// Placeholder screen for stay Map searches (under development).
///
/// Under Clean Architecture presentation guidelines, this screen uses localized
/// resources and central dimensions to render a standardized "Coming Soon" stub view.
class MapScreen extends StatelessWidget {
  /// Default constructor for Map screen.
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      appBar: AppBar(title: Text(strings.map)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.map_outlined, 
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