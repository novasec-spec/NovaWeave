import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';

/// Adaptive shell: NavigationBar on phones and tablets in portrait,
/// NavigationRail on wide screens (desktop and web).
class NovaScaffold extends StatelessWidget {
  const NovaScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onSelect(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 840;
    final current = navigationShell.currentIndex;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: current,
              onDestinationSelected: _onSelect,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final entry in primaryNavEntries)
                  NavigationRailDestination(
                    icon: Icon(entry.icon),
                    selectedIcon: Icon(entry.selectedIcon),
                    label: Text(entry.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: current,
        onDestinationSelected: _onSelect,
        destinations: [
          for (final entry in primaryNavEntries)
            NavigationDestination(
              icon: Icon(entry.icon),
              selectedIcon: Icon(entry.selectedIcon),
              label: entry.label,
            ),
        ],
      ),
    );
  }
}
