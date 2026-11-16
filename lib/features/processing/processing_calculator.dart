/// Value-addition catalogue and cost estimator for small food processors.
///
/// All monetary inputs must share one currency; outputs are in that currency.
/// Yields and costs are illustrative starting points: replace them with
/// measured figures from your own production runs.
library;

class ProcessingRecipe {
  const ProcessingRecipe({
    required this.id,
    required this.rawCrop,
    required this.product,
    required this.yieldKgPerRawKg,
    required this.unitSizeKg,
    required this.processingCostPerRawKg,
    required this.packagingCostPerUnit,
    required this.steps,
  });

  final String id;
  final String rawCrop;
  final String product;

  /// Finished-product kilograms produced per kilogram of raw input.
  final double yieldKgPerRawKg;

  /// Net weight of one saleable pack.
  final double unitSizeKg;

  /// Labour, energy and consumables per kilogram of raw input.
  final double processingCostPerRawKg;

  final double packagingCostPerUnit;
  final List<String> steps;
}

class ProcessingEstimate {
  const ProcessingEstimate({
    required this.rawCost,
    required this.processingCost,
    required this.packagingCost,
    required this.outputKg,
    required this.units,
    required this.costPerUnit,
    required this.suggestedPrice,
  });

  final double rawCost;
  final double processingCost;
  final double packagingCost;
  final double outputKg;
  final int units;
  final double costPerUnit;
  final double suggestedPrice;

  double get totalCost => rawCost + processingCost + packagingCost;
  bool get isViable => units > 0;
}

const List<ProcessingRecipe> processingRecipes = [
  ProcessingRecipe(
    id: 'tomato_paste',
    rawCrop: 'Tomato',
    product: 'Tomato paste',
    yieldKgPerRawKg: 0.22,
    unitSizeKg: 0.4,
    processingCostPerRawKg: 0.15,
    packagingCostPerUnit: 0.35,
    steps: [
      'Wash, sort and remove rotten fruit.',
      'Cook down until soft, then pass through a sieve to remove skins and seeds.',
      'Concentrate the pulp to paste consistency, season, and hot-fill into clean jars.',
      'Seal, pasteurise and label with batch and date.',
    ],
  ),
  ProcessingRecipe(
    id: 'mango_slices',
    rawCrop: 'Mango',
    product: 'Dried mango slices',
    yieldKgPerRawKg: 0.2,
    unitSizeKg: 0.1,
    processingCostPerRawKg: 0.4,
    packagingCostPerUnit: 0.25,
    steps: [
      'Select ripe, firm fruit; peel and slice evenly.',
      'Optional: dip in diluted citric acid to prevent browning.',
      'Dry in a solar or mechanical dryer until leathery (about 15% moisture).',
      'Cool, pack in sealed bags and store away from light.',
    ],
  ),
  ProcessingRecipe(
    id: 'mango_juice',
    rawCrop: 'Mango',
    product: 'Mango juice',
    yieldKgPerRawKg: 0.55,
    unitSizeKg: 0.5,
    processingCostPerRawKg: 0.1,
    packagingCostPerUnit: 0.3,
    steps: [
      'Wash, peel and destone the fruit.',
      'Pulp, dilute to taste and add a small amount of sugar if needed.',
      'Pasteurise (heat-treat) and hot-fill into bottles.',
      'Cool quickly and label.',
    ],
  ),
  ProcessingRecipe(
    id: 'cassava_flour',
    rawCrop: 'Cassava',
    product: 'Cassava flour',
    yieldKgPerRawKg: 0.3,
    unitSizeKg: 1,
    processingCostPerRawKg: 0.12,
    packagingCostPerUnit: 0.1,
    steps: [
      'Peel, wash and grate fresh roots within 24 hours of harvest.',
      'Press to remove excess water, then ferment or soak briefly if required.',
      'Dry the pulp fully, then mill and sieve into flour.',
      'Pack dry flour in moisture-proof bags.',
    ],
  ),
  ProcessingRecipe(
    id: 'groundnut_butter',
    rawCrop: 'Groundnut',
    product: 'Peanut butter',
    yieldKgPerRawKg: 0.85,
    unitSizeKg: 0.34,
    processingCostPerRawKg: 0.3,
    packagingCostPerUnit: 0.25,
    steps: [
      'Sort and roast shelled groundnuts evenly.',
      'Cool, remove skins, and grind to a smooth paste.',
      'Blend in salt or sugar to taste if desired.',
      'Jar, seal and label.',
    ],
  ),
  ProcessingRecipe(
    id: 'pineapple_jam',
    rawCrop: 'Pineapple',
    product: 'Pineapple jam',
    yieldKgPerRawKg: 0.7,
    unitSizeKg: 0.25,
    processingCostPerRawKg: 0.25,
    packagingCostPerUnit: 0.2,
    steps: [
      'Peel, core and dice the fruit.',
      'Cook with sugar and a little lemon juice until the set point is reached.',
      'Hot-fill sterilised jars and seal immediately.',
      'Label with batch code and best-before date.',
    ],
  ),
];

/// Estimates cost, output and a suggested pack price for one batch.
///
/// [marginPct] is the target gross margin on sales (0 to 90). The suggested
/// price is `costPerUnit / (1 - marginPct / 100)`.
ProcessingEstimate estimateBatch({
  required ProcessingRecipe recipe,
  required double rawKg,
  required double rawPricePerKg,
  required double marginPct,
}) {
  if (rawKg <= 0) {
    throw ArgumentError.value(rawKg, 'rawKg', 'must be greater than zero');
  }
  if (rawPricePerKg < 0) {
    throw ArgumentError.value(
      rawPricePerKg,
      'rawPricePerKg',
      'cannot be negative',
    );
  }
  if (marginPct < 0 || marginPct >= 90) {
    throw ArgumentError.value(marginPct, 'marginPct', 'must be in [0, 90)');
  }

  final outputKg = rawKg * recipe.yieldKgPerRawKg;
  final units = (outputKg / recipe.unitSizeKg).floor();
  final rawCost = rawKg * rawPricePerKg;
  final processingCost = rawKg * recipe.processingCostPerRawKg;
  final packagingCost = units * recipe.packagingCostPerUnit;
  final total = rawCost + processingCost + packagingCost;
  final costPerUnit = units > 0 ? total / units : 0.0;
  final suggestedPrice = units > 0 ? costPerUnit / (1 - marginPct / 100) : 0.0;

  return ProcessingEstimate(
    rawCost: rawCost,
    processingCost: processingCost,
    packagingCost: packagingCost,
    outputKg: outputKg,
    units: units,
    costPerUnit: costPerUnit,
    suggestedPrice: suggestedPrice,
  );
}
