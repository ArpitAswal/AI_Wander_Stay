import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => _onTap(context, index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: strings.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.category_outlined),
            selectedIcon: const Icon(Icons.category),
            label: strings.categories,
          ),
          NavigationDestination(
            icon: const Icon(Icons.map_outlined),
            selectedIcon: const Icon(Icons.map),
            label: strings.map,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: strings.history,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: strings.profile,
          ),
        ],
      ),
    );
  }
}
