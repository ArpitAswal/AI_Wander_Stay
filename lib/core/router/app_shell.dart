import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/router/app_navigation_observer.dart';
import 'package:wanderstay/core/router/app_routes.dart';

/// Adaptive root navigation shell hosting WanderStay's primary tabs
/// (`Explore`, `Saved`, `Profile`) via [StatefulNavigationShell].
///
/// Automatically switches between a bottom [NavigationBar] on Compact viewports
/// (`< 600dp` or short height `<= 550dp`) and a persistent side [NavigationRail]
/// on Medium+ viewports (`context.usesNavigationRail`).
class AppShell extends StatelessWidget {
  /// Creates the adaptive navigation shell around [navigationShell].
  const AppShell({
    required this.navigationShell,
    super.key,
  });

  /// GoRouter stateful branch controller preserving scroll and widget state per tab.
  final StatefulNavigationShell navigationShell;

  static const List<String> _branchNames = <String>[
    AppRouteNames.explore,
    AppRouteNames.saved,
    AppRouteNames.profile,
  ];

  static const List<NavigationDestination> _destinations =
      <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.explore_outlined),
      selectedIcon: Icon(Icons.explore),
      label: 'Explore',
    ),
    NavigationDestination(
      icon: Icon(Icons.bookmark_border),
      selectedIcon: Icon(Icons.bookmark),
      label: 'Saved',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: 'Profile',
    ),
  ];

  static const List<NavigationRailDestination> _railDestinations =
      <NavigationRailDestination>[
    NavigationRailDestination(
      icon: Icon(Icons.explore_outlined),
      selectedIcon: Icon(Icons.explore),
      label: Text('Explore'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.bookmark_border),
      selectedIcon: Icon(Icons.bookmark),
      label: Text('Saved'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: Text('Profile'),
    ),
  ];

  void _onDestinationSelected(int index) {
    if (index != navigationShell.currentIndex) {
      AppNavigationObserver.logTabSwitch(_branchNames[index]);
    }
    navigationShell.goBranch(
      index,
      // Re-tapping the active tab returns it to its branch root.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (context.usesNavigationRail) {
      return Scaffold(
        body: Row(
          children: <Widget>[
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onDestinationSelected,
              labelType: NavigationRailLabelType.all,
              destinations: _railDestinations,
            ),
            const VerticalDivider(),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: _destinations,
      ),
    );
  }
}
