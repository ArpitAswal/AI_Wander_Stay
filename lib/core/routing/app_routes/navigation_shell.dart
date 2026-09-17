import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:wander_stay/core/constants/app_dimens.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

import '../../../core/extensions/app_strings.dart';

/// Main navigation shell containing the bottom navigation bar and managing the nested route branches.
///
/// Under Clean Architecture, the navigation shell remains thin and focuses strictly on
/// translating branch actions to GoRouter instructions. It adapts index selection and supports
/// localization changes dynamically.
class MainNavigationShell extends StatelessWidget {
  /// The stateful navigation shell instance containing index state and branch routers.
  final StatefulNavigationShell navigationShell;

  /// Default constructor for MainNavigationShell.
  const MainNavigationShell({super.key, required this.navigationShell});

  /// Handles branch selection. If the user taps the currently active tab, GoRouter
  /// is configured to reset the active branch back to its root route.
  void _onTap(BuildContext context, int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watch localized strings using the context extension to ensure dynamic updates
    final strings = context.strings;
    final theme = Theme.of(context);

    return Scaffold(
      extendBody: true, // Allow body to scroll behind the floating nav bar
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: AppDimens.containerPadding,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32.0),
              boxShadow: [
                BoxShadow(
                  color: context.colorScheme.onSurfaceVariant,
                  blurRadius: 12,
                  spreadRadius: 0.0,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32.0),
              child: Style1BottomNavBar(
                navBarConfig: NavBarConfig(
                  selectedIndex: navigationShell.currentIndex,
                  onItemSelected: (index) => _onTap(context, index),
                  items: [
                    ItemConfig(
                      icon: const Icon(Icons.home),
                      inactiveIcon: const Icon(Icons.home_outlined),
                      title: strings.home,
                      textStyle: context.textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      activeForegroundColor: theme.colorScheme.primaryContainer,
                      inactiveForegroundColor:
                          theme.colorScheme.onSurfaceVariant,
                    ),
                    ItemConfig(
                      icon: const Icon(Icons.category),
                      inactiveIcon: const Icon(Icons.category_outlined),
                      title: strings.categories,
                      textStyle: context.textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      activeForegroundColor: theme.colorScheme.primaryContainer,
                      inactiveForegroundColor:
                          theme.colorScheme.onSurfaceVariant,
                    ),
                    ItemConfig(
                      icon: const Icon(Icons.map),
                      inactiveIcon: const Icon(Icons.map_outlined),
                      textStyle: context.textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      title: strings.map,
                      activeForegroundColor: theme.colorScheme.primaryContainer,
                      inactiveForegroundColor:
                          theme.colorScheme.onSurfaceVariant,
                    ),
                    ItemConfig(
                      icon: const Icon(Icons.history),
                      inactiveIcon: const Icon(Icons.history_outlined),
                      title: strings.history,
                      textStyle: context.textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      activeForegroundColor: theme.colorScheme.primaryContainer,
                      inactiveForegroundColor:
                          theme.colorScheme.onSurfaceVariant,
                    ),
                    ItemConfig(
                      icon: const Icon(Icons.person),
                      inactiveIcon: const Icon(Icons.person_outline),
                      title: strings.profile,
                      textStyle: context.textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      activeForegroundColor: theme.colorScheme.primaryContainer,
                      inactiveForegroundColor:
                          theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
