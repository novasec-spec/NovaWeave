import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/community/community_screen.dart';
import '../../features/crop_protection/crop_protection_screen.dart';
import '../../features/food_loss/food_loss_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/learn/learn_screen.dart';
import '../../features/marketplace/marketplace_screen.dart';
import '../../features/processing/processing_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/research/research_screen.dart';
import '../widgets/nova_scaffold.dart';

/// Route paths, kept in one place so screens never hard-code strings.
abstract final class Routes {
  static const home = '/';
  static const protect = '/protect';
  static const research = '/research';
  static const community = '/community';
  static const market = '/market';
  static const foodLoss = '/food-loss';
  static const processing = '/processing';
  static const learn = '/learn';
  static const profile = '/profile';
}

/// Five primary destinations live in the adaptive shell (bottom bar on phones,
/// rail on wide screens). Secondary modules are pushed full-screen from Home.
GoRouter buildAppRouter() {
  return GoRouter(
    initialLocation: Routes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            NovaScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.protect,
                builder: (context, state) => const CropProtectionScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.research,
                builder: (context, state) => const ResearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.community,
                builder: (context, state) => const CommunityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.market,
                builder: (context, state) => const MarketplaceScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.foodLoss,
        builder: (context, state) => const FoodLossScreen(),
      ),
      GoRoute(
        path: Routes.processing,
        builder: (context, state) => const ProcessingScreen(),
      ),
      GoRoute(
        path: Routes.learn,
        builder: (context, state) => const LearnScreen(),
      ),
      GoRoute(
        path: Routes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );
}

/// Bottom-bar / rail entries for the adaptive shell.
typedef NavEntry = ({IconData icon, IconData selectedIcon, String label});

const List<NavEntry> primaryNavEntries = [
  (icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
  (icon: Icons.shield_outlined, selectedIcon: Icons.shield, label: 'Protect'),
  (
    icon: Icons.science_outlined,
    selectedIcon: Icons.science,
    label: 'Research',
  ),
  (icon: Icons.forum_outlined, selectedIcon: Icons.forum, label: 'Community'),
  (
    icon: Icons.storefront_outlined,
    selectedIcon: Icons.storefront,
    label: 'Market',
  ),
];
