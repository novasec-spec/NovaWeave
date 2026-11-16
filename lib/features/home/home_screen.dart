import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../../core/widgets/common.dart';
import '../community/community_store.dart';
import '../crop_protection/risk_model.dart';
import '../learn/learn_store.dart';
import '../marketplace/marketplace_store.dart';
import '../profile/profile_store.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileStore>();
    final community = context.watch<CommunityStore>();
    final market = context.watch<MarketplaceStore>();
    final learn = context.watch<LearnStore>();
    final theme = Theme.of(context);

    final forecast = BlightRiskModel.forecast(BlightRiskModel.sampleWeek);
    final warnings = BlightRiskModel.warnings(forecast);
    final todayRisk = forecast.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NovaWeave'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push(Routes.profile),
          ),
        ],
      ),
      body: PageList(
        children: [
          Text(
            profile.hasProfile
                ? 'Hello, ${profile.displayName}'
                : 'Welcome to NovaWeave',
            style: theme.textTheme.headlineSmall,
          ),
          Text(
            'Connecting knowledge. Protecting agriculture. Transforming food systems.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              KpiTile(
                label: 'Disease risk today (sample)',
                value: _riskLabel(todayRisk.level),
                icon: Icons.thunderstorm_outlined,
                color: _riskColor(theme, todayRisk.level),
              ),
              KpiTile(
                label: 'Community posts',
                value: '${community.posts.length}',
                icon: Icons.forum_outlined,
              ),
              KpiTile(
                label: 'Open listings',
                value: '${market.listings.length}',
                icon: Icons.storefront_outlined,
              ),
              KpiTile(
                label: 'Lessons complete',
                value: '${learn.completedCount}/${learn.totalLessons}',
                icon: Icons.school_outlined,
              ),
            ],
          ),
          if (warnings.isNotEmpty)
            SectionCard(
              title: 'Early warnings',
              icon: Icons.notification_important_outlined,
              trailing: TextButton(
                onPressed: () => context.go(Routes.protect),
                child: const Text('Details'),
              ),
              child: Column(
                children: [
                  for (final w in warnings.take(2))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.warning_amber_rounded,
                        color: w.level == RiskLevel.high
                            ? theme.colorScheme.error
                            : theme.colorScheme.tertiary,
                      ),
                      title: Text(w.title),
                      subtitle: Text(w.detail),
                    ),
                ],
              ),
            ),
          SectionCard(
            title: 'Modules',
            icon: Icons.apps,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = (constraints.maxWidth / 170).floor().clamp(
                  2,
                  4,
                );
                return GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.25,
                  children: [for (final m in _modules) _ModuleTile(module: m)],
                );
              },
            ),
          ),
          const SectionCard(
            title: 'Intelligence engines',
            icon: Icons.memory,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _EngineLine(
                  'Symptom diagnosis',
                  'Transparent rule-based knowledge base; works offline.',
                ),
                _EngineLine(
                  'Disease risk model',
                  'Leaf-wetness and temperature rules; forecast-ready.',
                ),
                _EngineLine(
                  'Shelf-life model',
                  'Q10 storage kinetics with humidity penalty.',
                ),
                _EngineLine(
                  'Research retrieval',
                  'Live search of the open OpenAlex scholarly index.',
                ),
                _EngineLine(
                  'Photo diagnosis',
                  'Computer-vision model: on the roadmap, not in this build.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _riskLabel(RiskLevel level) => switch (level) {
    RiskLevel.high => 'High',
    RiskLevel.moderate => 'Moderate',
    RiskLevel.low => 'Low',
  };

  static Color _riskColor(ThemeData theme, RiskLevel level) => switch (level) {
    RiskLevel.high => theme.colorScheme.error,
    RiskLevel.moderate => theme.colorScheme.tertiary,
    RiskLevel.low => theme.colorScheme.primary,
  };
}

class _Module {
  const _Module(this.label, this.icon, this.route, {this.isBranch = false});

  final String label;
  final IconData icon;
  final String route;
  final bool isBranch;
}

const List<_Module> _modules = [
  _Module(
    'Crop protection',
    Icons.shield_outlined,
    Routes.protect,
    isBranch: true,
  ),
  _Module('Food loss', Icons.inventory_2_outlined, Routes.foodLoss),
  _Module(
    'Processing',
    Icons.precision_manufacturing_outlined,
    Routes.processing,
  ),
  _Module('Research', Icons.science_outlined, Routes.research, isBranch: true),
  _Module('Community', Icons.forum_outlined, Routes.community, isBranch: true),
  _Module(
    'Marketplace',
    Icons.storefront_outlined,
    Routes.market,
    isBranch: true,
  ),
  _Module('AgriLearn', Icons.school_outlined, Routes.learn),
  _Module('Profile', Icons.person_outline, Routes.profile),
];

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({required this.module});

  final _Module module;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          // Shell branches switch tabs; full-screen routes are pushed so Back works.
          if (module.isBranch) {
            context.go(module.route);
          } else {
            context.push(module.route);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(module.icon, color: scheme.primary, size: 28),
              const SizedBox(height: 8),
              Text(
                module.label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EngineLine extends StatelessWidget {
  const _EngineLine(this.title, this.detail);

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          Text(detail, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
