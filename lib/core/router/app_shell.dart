import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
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

  static List<NavigationDestination> _destinations(AppLocalizations l10n) =>
      <NavigationDestination>[
        NavigationDestination(
          icon: const Icon(Icons.explore_outlined),
          selectedIcon: const Icon(Icons.explore),
          label: l10n.navExplore,
        ),
        NavigationDestination(
          icon: const Icon(Icons.bookmark_border),
          selectedIcon: const Icon(Icons.bookmark),
          label: l10n.navSaved,
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_outline),
          selectedIcon: const Icon(Icons.person),
          label: l10n.navProfile,
        ),
      ];

  static List<NavigationRailDestination> _railDestinations(
    AppLocalizations l10n,
  ) =>
      <NavigationRailDestination>[
        NavigationRailDestination(
          icon: const Icon(Icons.explore_outlined),
          selectedIcon: const Icon(Icons.explore),
          label: Text(l10n.navExplore),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.bookmark_border),
          selectedIcon: const Icon(Icons.bookmark),
          label: Text(l10n.navSaved),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.person_outline),
          selectedIcon: const Icon(Icons.person),
          label: Text(l10n.navProfile),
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
    final AppLocalizations l10n = AppLocalization.of(context);

    if (context.usesNavigationRail) {
      return Scaffold(
        body: Row(
          children: <Widget>[
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onDestinationSelected,
              labelType: NavigationRailLabelType.all,
              leading: _RailBrandHeader(appTitle: l10n.appTitle),
              destinations: _railDestinations(l10n),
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
        destinations: _destinations(l10n),
      ),
    );
  }
}

class _RailBrandHeader extends StatelessWidget {
  const _RailBrandHeader({required this.appTitle});

  final String appTitle;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: appTitle,
      image: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            AppAssets.appLogo,
            width: 44,
            height: 44,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
