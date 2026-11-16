import 'package:flutter/material.dart';

import '../../core/widgets/common.dart';
import 'processing_calculator.dart';

class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({super.key});

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  ProcessingRecipe _recipe = processingRecipes.first;
  final _rawKgCtrl = TextEditingController(text: '100');
  final _priceCtrl = TextEditingController(text: '0.50');
  final _marginCtrl = TextEditingController(text: '30');

  @override
  void dispose() {
    _rawKgCtrl.dispose();
    _priceCtrl.dispose();
    _marginCtrl.dispose();
    super.dispose();
  }

  void _recalculate() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rawKg = parseDecimal(_rawKgCtrl.text);
    final price = parseDecimal(_priceCtrl.text);
    final margin = parseDecimal(_marginCtrl.text);

    ProcessingEstimate? estimate;
    String? error;
    if (rawKg == null || price == null || margin == null) {
      error = 'Enter numbers for quantity, price and margin.';
    } else if (rawKg <= 0) {
      error = 'Quantity must be greater than zero.';
    } else if (margin < 0 || margin >= 90) {
      error = 'Margin must be between 0 and 90 %.';
    } else {
      estimate = estimateBatch(
        recipe: _recipe,
        rawKg: rawKg,
        rawPricePerKg: price,
        marginPct: margin,
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Food Processing & Value Addition')),
      body: PageList(
        children: [
          SectionCard(
            title: 'Batch cost estimator',
            icon: Icons.calculate_outlined,
            child: Column(
              children: [
                DropdownButtonFormField<ProcessingRecipe>(
                  initialValue: _recipe,
                  decoration: const InputDecoration(
                    labelText: 'Product to make',
                  ),
                  items: [
                    for (final r in processingRecipes)
                      DropdownMenuItem(
                        value: r,
                        child: Text(
                          '${r.product} (from ${r.rawCrop.toLowerCase()})',
                        ),
                      ),
                  ],
                  onChanged: (r) {
                    if (r != null) {
                      setState(() => _recipe = r);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _rawKgCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Raw material (kg)',
                  ),
                  onChanged: (_) => _recalculate(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Raw price per kg (your currency)',
                  ),
                  onChanged: (_) => _recalculate(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _marginCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Target margin (%)',
                  ),
                  onChanged: (_) => _recalculate(),
                ),
              ],
            ),
          ),
          if (error != null)
            InfoBanner(
              message: error,
              icon: Icons.error_outline,
              isWarning: true,
            )
          else if (estimate != null)
            _EstimateCard(estimate: estimate, recipe: _recipe, theme: theme),
          SectionCard(
            title: 'How to make ${_recipe.product.toLowerCase()}',
            icon: Icons.format_list_numbered,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < _recipe.steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('${i + 1}. ${_recipe.steps[i]}'),
                  ),
              ],
            ),
          ),
          SectionCard(
            title: 'Ideas for surplus produce',
            icon: Icons.lightbulb_outline,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in processingRecipes)
                  ActionChip(
                    avatar: const Icon(Icons.add_circle_outline, size: 18),
                    label: Text('${r.rawCrop} → ${r.product}'),
                    onPressed: () => setState(() => _recipe = r),
                  ),
              ],
            ),
          ),
          const InfoBanner(
            icon: Icons.info_outline,
            message:
                'Yields and costs are starting estimates. Enter all money values in one '
                'currency and replace the defaults with your measured figures.',
          ),
        ],
      ),
    );
  }
}

class _EstimateCard extends StatelessWidget {
  const _EstimateCard({
    required this.estimate,
    required this.recipe,
    required this.theme,
  });

  final ProcessingEstimate estimate;
  final ProcessingRecipe recipe;
  final ThemeData theme;

  String _money(double v) => v.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    if (!estimate.isViable) {
      return InfoBanner(
        icon: Icons.scale_outlined,
        isWarning: true,
        message:
            'This quantity yields less than one ${recipe.unitSizeKg} kg pack. '
            'Increase the raw material.',
      );
    }
    return SectionCard(
      title: 'Estimate',
      icon: Icons.insights_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row('Finished output', '${estimate.outputKg.toStringAsFixed(1)} kg'),
          _row('Saleable packs', '${estimate.units}'),
          _row('Raw material cost', _money(estimate.rawCost)),
          _row('Processing cost', _money(estimate.processingCost)),
          _row('Packaging cost', _money(estimate.packagingCost)),
          const Divider(),
          _row('Total batch cost', _money(estimate.totalCost), bold: true),
          _row('Cost per pack', _money(estimate.costPerUnit)),
          _row(
            'Suggested pack price',
            _money(estimate.suggestedPrice),
            bold: true,
            highlight: true,
          ),
        ],
      ),
    );
  }

  Widget _row(
    String label,
    String value, {
    bool bold = false,
    bool highlight = false,
  }) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: highlight ? theme.colorScheme.primary : null,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
