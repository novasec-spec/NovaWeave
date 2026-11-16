import 'package:flutter_test/flutter_test.dart';
import 'package:nova_weave/features/processing/processing_calculator.dart';

void main() {
  final paste = processingRecipes.firstWhere((r) => r.id == 'tomato_paste');

  group('estimateBatch', () {
    test('computes output, packs and costs from first principles', () {
      // 100 kg tomato -> 22 kg paste -> 55 packs of 0.4 kg.
      final e = estimateBatch(
        recipe: paste,
        rawKg: 100,
        rawPricePerKg: 0.5,
        marginPct: 30,
      );

      expect(e.outputKg, closeTo(22, 1e-9));
      expect(e.units, 55);
      expect(e.rawCost, closeTo(50, 1e-9));
      expect(e.processingCost, closeTo(15, 1e-9));
      expect(e.packagingCost, closeTo(55 * 0.35, 1e-9));
      expect(e.totalCost, closeTo(50 + 15 + 55 * 0.35, 1e-9));
      expect(e.costPerUnit, closeTo(e.totalCost / 55, 1e-9));
    });

    test('suggested price achieves the target gross margin', () {
      final e = estimateBatch(
        recipe: paste,
        rawKg: 100,
        rawPricePerKg: 0.5,
        marginPct: 30,
      );
      // margin = (price - cost) / price  =>  cost = price * (1 - margin)
      expect(e.costPerUnit / e.suggestedPrice, closeTo(0.7, 1e-9));
    });

    test('flags batches too small to produce one pack', () {
      final e = estimateBatch(
        recipe: paste,
        rawKg: 1,
        rawPricePerKg: 0.5,
        marginPct: 20,
      );
      expect(e.units, 0);
      expect(e.isViable, isFalse);
      expect(e.suggestedPrice, 0);
    });

    test('rejects invalid inputs', () {
      expect(
        () => estimateBatch(
          recipe: paste,
          rawKg: 0,
          rawPricePerKg: 1,
          marginPct: 10,
        ),
        throwsArgumentError,
      );
      expect(
        () => estimateBatch(
          recipe: paste,
          rawKg: 10,
          rawPricePerKg: -1,
          marginPct: 10,
        ),
        throwsArgumentError,
      );
      expect(
        () => estimateBatch(
          recipe: paste,
          rawKg: 10,
          rawPricePerKg: 1,
          marginPct: 90,
        ),
        throwsArgumentError,
      );
    });
  });

  test('every recipe has steps and positive yields', () {
    for (final r in processingRecipes) {
      expect(r.steps, isNotEmpty, reason: r.id);
      expect(r.yieldKgPerRawKg, greaterThan(0), reason: r.id);
      expect(r.unitSizeKg, greaterThan(0), reason: r.id);
    }
  });
}
