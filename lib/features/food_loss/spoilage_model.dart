/// Post-harvest shelf-life estimator.
///
/// Model: shelfLife = baseShelfLife * Q10^((refTemp - storageTemp) / 10)
///
/// Q10 = 2 is a common rule of thumb: every 10 °C of cooling roughly doubles
/// storage life for perishable produce. A humidity penalty applies when storage
/// RH falls outside the product's optimal band. Base values are illustrative
/// defaults; calibrate them with local trial data before relying on them.
library;

import 'dart:math' as math;

class PerishableProduct {
  const PerishableProduct({
    required this.id,
    required this.name,
    required this.baseShelfLifeDays,
    required this.refTempC,
    required this.rhMin,
    required this.rhMax,
  });

  final String id;
  final String name;

  /// Expected shelf life in days when stored at [refTempC].
  final double baseShelfLifeDays;
  final double refTempC;
  final double rhMin;
  final double rhMax;
}

enum SpoilageStatus { good, watch, critical, spoiled }

class SpoilageAssessment {
  const SpoilageAssessment({
    required this.shelfLifeDays,
    required this.remainingDays,
    required this.status,
    required this.humidityOk,
    required this.recommendations,
  });

  final double shelfLifeDays;
  final double remainingDays;
  final SpoilageStatus status;
  final bool humidityOk;
  final List<String> recommendations;
}

const double q10 = 2.0;
const double humidityPenalty = 0.8;

const List<PerishableProduct> perishableProducts = [
  PerishableProduct(
    id: 'tomato',
    name: 'Tomatoes (ripe)',
    baseShelfLifeDays: 10,
    refTempC: 10,
    rhMin: 85,
    rhMax: 95,
  ),
  PerishableProduct(
    id: 'leafy',
    name: 'Leafy greens',
    baseShelfLifeDays: 7,
    refTempC: 0,
    rhMin: 95,
    rhMax: 100,
  ),
  PerishableProduct(
    id: 'mango',
    name: 'Mangoes (ripe)',
    baseShelfLifeDays: 10,
    refTempC: 10,
    rhMin: 85,
    rhMax: 90,
  ),
  PerishableProduct(
    id: 'potato',
    name: 'Potatoes (table)',
    baseShelfLifeDays: 90,
    refTempC: 8,
    rhMin: 90,
    rhMax: 95,
  ),
  PerishableProduct(
    id: 'cassava',
    name: 'Cassava (fresh roots)',
    baseShelfLifeDays: 3,
    refTempC: 20,
    rhMin: 85,
    rhMax: 90,
  ),
  PerishableProduct(
    id: 'maize',
    name: 'Maize grain (dried)',
    baseShelfLifeDays: 365,
    refTempC: 15,
    rhMin: 60,
    rhMax: 70,
  ),
];

abstract final class SpoilageModel {
  static double shelfLifeDays({
    required PerishableProduct product,
    required double storageTempC,
    required double storageRhPct,
  }) {
    final tempFactor = math
        .pow(q10, (product.refTempC - storageTempC) / 10)
        .toDouble();
    final rhOk = storageRhPct >= product.rhMin && storageRhPct <= product.rhMax;
    final rhFactor = rhOk ? 1.0 : humidityPenalty;
    return product.baseShelfLifeDays * tempFactor * rhFactor;
  }

  static SpoilageAssessment assess({
    required PerishableProduct product,
    required double storageTempC,
    required double storageRhPct,
    required double daysSinceHarvest,
  }) {
    final shelfLife = shelfLifeDays(
      product: product,
      storageTempC: storageTempC,
      storageRhPct: storageRhPct,
    );
    final remaining = shelfLife - daysSinceHarvest;
    final rhOk = storageRhPct >= product.rhMin && storageRhPct <= product.rhMax;

    final SpoilageStatus status;
    if (remaining <= 0) {
      status = SpoilageStatus.spoiled;
    } else if (remaining <= 2) {
      status = SpoilageStatus.critical;
    } else if (remaining <= shelfLife * 0.25) {
      status = SpoilageStatus.watch;
    } else {
      status = SpoilageStatus.good;
    }

    final recs = <String>[];
    switch (status) {
      case SpoilageStatus.spoiled:
        recs.add(
          'Past expected shelf life: sort out spoiled produce and process or compost the rest now.',
        );
      case SpoilageStatus.critical:
        recs.add('Sell, process or consume within 48 hours.');
      case SpoilageStatus.watch:
        recs.add(
          'Prioritise this lot for sale or value addition in the next few days.',
        );
      case SpoilageStatus.good:
        recs.add(
          'Storage is on track. Keep checking for early rot or wilting.',
        );
    }
    if (storageTempC > product.refTempC) {
      recs.add(
        'Cool the store toward ${product.refTempC.toStringAsFixed(0)} °C. '
        'Each 10 °C reduction roughly doubles shelf life.',
      );
    }
    if (!rhOk) {
      recs.add(
        'Adjust humidity to ${product.rhMin.toStringAsFixed(0)}–'
        '${product.rhMax.toStringAsFixed(0)} % to slow moisture loss or mould.',
      );
    }
    recs.add(
      'Remove damaged units quickly; one rotten item spreads spoilage to its neighbours.',
    );

    return SpoilageAssessment(
      shelfLifeDays: shelfLife,
      remainingDays: remaining,
      status: status,
      humidityOk: rhOk,
      recommendations: recs,
    );
  }
}
