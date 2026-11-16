import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/widgets/common.dart';
import 'spoilage_model.dart';

class FoodLossScreen extends StatefulWidget {
  const FoodLossScreen({super.key});

  @override
  State<FoodLossScreen> createState() => _FoodLossScreenState();
}

class _FoodLossScreenState extends State<FoodLossScreen> {
  PerishableProduct _product = perishableProducts.first;
  double _temp = 14;
  double _rh = 85;
  double _days = 2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = SpoilageModel.assess(
      product: _product,
      storageTempC: _temp,
      storageRhPct: _rh,
      daysSinceHarvest: _days,
    );
    final (statusLabel, statusColor) = switch (result.status) {
      SpoilageStatus.good => ('On track', theme.colorScheme.primary),
      SpoilageStatus.watch => ('Watch closely', theme.colorScheme.tertiary),
      SpoilageStatus.critical => ('Critical', theme.colorScheme.error),
      SpoilageStatus.spoiled => ('Past shelf life', theme.colorScheme.error),
    };
    final progress = result.shelfLifeDays <= 0
        ? 0.0
        : (result.remainingDays / result.shelfLifeDays).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Loss Prevention'),
        actions: [
          IconButton(
            tooltip: 'Value addition for surplus produce',
            icon: const Icon(Icons.precision_manufacturing_outlined),
            onPressed: () => context.push(Routes.processing),
          ),
        ],
      ),
      body: PageList(
        children: [
          const InfoBanner(
            icon: Icons.lightbulb_outline,
            message:
                'Predictive spoilage estimate based on a Q10 storage model. Base '
                'shelf lives are illustrative; calibrate with local trials.',
          ),
          SectionCard(
            title: 'Produce and storage',
            icon: Icons.inventory_2_outlined,
            child: Column(
              children: [
                DropdownButtonFormField<PerishableProduct>(
                  initialValue: _product,
                  decoration: const InputDecoration(labelText: 'Product'),
                  items: [
                    for (final p in perishableProducts)
                      DropdownMenuItem(value: p, child: Text(p.name)),
                  ],
                  onChanged: (p) {
                    if (p != null) setState(() => _product = p);
                  },
                ),
                const SizedBox(height: 12),
                _Slider(
                  label: 'Storage temperature',
                  value: _temp,
                  unit: '°C',
                  min: -2,
                  max: 35,
                  onChanged: (v) => setState(() => _temp = v),
                ),
                _Slider(
                  label: 'Storage humidity',
                  value: _rh,
                  unit: '%',
                  min: 30,
                  max: 100,
                  onChanged: (v) => setState(() => _rh = v),
                ),
                _Slider(
                  label: 'Days since harvest',
                  value: _days,
                  unit: 'days',
                  min: 0,
                  max: 60,
                  onChanged: (v) => setState(() => _days = v),
                ),
              ],
            ),
          ),
          SectionCard(
            title: 'Estimated remaining shelf life',
            icon: Icons.timelapse,
            trailing: Chip(
              label: Text(statusLabel),
              labelStyle: TextStyle(color: statusColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.remainingDays <= 0
                      ? 'Expired by ${(-result.remainingDays).toStringAsFixed(1)} days'
                      : '${result.remainingDays.toStringAsFixed(1)} days left '
                            '(of ${result.shelfLifeDays.toStringAsFixed(1)} expected)',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: progress,
                  color: statusColor,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 16),
                Text('What to do', style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                for (final rec in result.recommendations)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('• $rec'),
                  ),
              ],
            ),
          ),
          SectionCard(
            title: 'Loss prevention checklist',
            icon: Icons.checklist_rtl,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• Harvest in the cool part of the day and shade produce quickly.',
                ),
                SizedBox(height: 4),
                Text('• Grade, clean and remove damaged units before storage.'),
                SizedBox(height: 4),
                Text(
                  '• Use crates that allow airflow; avoid stacking too high.',
                ),
                SizedBox(height: 4),
                Text(
                  '• Keep ethylene-producing and ethylene-sensitive produce apart.',
                ),
                SizedBox(height: 4),
                Text(
                  '• Dry grain to safe moisture before storing to prevent mould and insects.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Slider extends StatelessWidget {
  const _Slider({
    required this.label,
    required this.value,
    required this.unit,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final String unit;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.round()} $unit'),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min).round(),
          label: '${value.round()}',
          onChanged: onChanged,
        ),
      ],
    );
  }
}
