import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/extensions/app_strings.dart';

/// Screen widget for the primary application Home view.
///
/// In compliance with Clean Architecture and the routing restructure of Phase 4,
/// this screen is a pure presentation component. It relies on the global session state
/// managed at the app level. Authentication actions (like sign out) are owned exclusively
/// by the Profile section, keeping the Home codebase decoupled.
class HomeScreen extends StatelessWidget {
  /// Default constructor for Home screen.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Resolve current authenticated user profile for greeting banner.
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? user?.email ?? 'Traveler';
    final strings = context.strings;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.homeTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimens.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Localized greeting with user display name
            Text(
              '${strings.helloMessage}\n$displayName!',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppDimens.spacingMedium),
            
            // Start Exploring CTA container
            Container(
              padding: const EdgeInsets.all(AppDimens.paddingLarge),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.readyForAdventure,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppDimens.spacingSmall),
                        ElevatedButton(
                          onPressed: () {
                            // Navigation or search logic to explore stays.
                          },
                          child: Text(strings.startExploring),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.flight_takeoff, size: AppDimens.iconSizeLarge),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spacingExtraLarge),
            
            // Recommendation Section header
            Text(
              strings.recommendedForYou,
              style: const TextStyle(
                fontSize: AppDimens.fontSizeSubheader,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppDimens.spacingHeader),
            
            // Empty state placeholder for listings search results
            Center(
              child: Padding(
                padding: const EdgeInsets.all(AppDimens.paddingExtraLarge),
                child: Column(
                  children: [
                    Icon(
                      Icons.explore_off_outlined,
                      size: AppDimens.iconSizeXLarge,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: AppDimens.spacingHeader),
                    Text(
                      strings.noListingsAvailable,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
