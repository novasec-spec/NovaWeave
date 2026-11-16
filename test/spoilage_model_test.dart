import 'package:flutter_test/flutter_test.dart';
import 'package:nova_weave/features/food_loss/spoilage_model.dart';

PerishableProduct product(String id) =>
    perishableProducts.firstWhere((p) => p.id == id);

void main() {
  group('SpoilageModel.shelfLifeDays', () {
    test(
      'equals base shelf life at the reference temperature and in-range RH',
      () {
        final tomato = product('tomato');
        final days = SpoilageModel.shelfLifeDays(
          product: tomato,
          storageTempC: tomato.refTempC,
          storageRhPct: 90,
        );
        expect(days, closeTo(tomato.baseShelfLifeDays, 1e-9));
      },
    );

    test(
      'doubles for every 10 °C of cooling below the reference (Q10 = 2)',
      () {
        final tomato = product('tomato');
        final warm = SpoilageModel.shelfLifeDays(
          product: tomato,
          storageTempC: 10,
          storageRhPct: 90,
        );
        final cooler = SpoilageModel.shelfLifeDays(
          product: tomato,
          storageTempC: 0,
          storageRhPct: 90,
        );
        expect(cooler, closeTo(warm * 2, 1e-9));
      },
    );

    test('applies the humidity penalty outside the optimal band', () {
      final tomato = product('tomato');
      final inBand = SpoilageModel.shelfLifeDays(
        product: tomato,
        storageTempC: 10,
        storageRhPct: 90,
      );
      final dry = SpoilageModel.shelfLifeDays(
        product: tomato,
        storageTempC: 10,
        storageRhPct: 60,
      );
      expect(dry, closeTo(inBand * humidityPenalty, 1e-9));
    });
  });

  group('SpoilageModel.assess', () {
    test('reports spoiled once days since harvest exceed shelf life', () {
      final r = SpoilageModel.assess(
        product: product('cassava'),
        storageTempC: 20,
        storageRhPct: 88,
        daysSinceHarvest: 10,
      );
      expect(r.status, SpoilageStatus.spoiled);
      expect(r.remainingDays, lessThan(0));
    });

    test('reports good for fresh produce in cold, humid storage', () {
      final r = SpoilageModel.assess(
        product: product('leafy'),
        storageTempC: 0,
        storageRhPct: 97,
        daysSinceHarvest: 0,
      );
      expect(r.status, SpoilageStatus.good);
    });

    test('recommends cooling when storage is warmer than reference', () {
      final r = SpoilageModel.assess(
        product: product('potato'),
        storageTempC: 25,
        storageRhPct: 92,
        daysSinceHarvest: 1,
      );
      expect(
        r.recommendations.any((s) => s.contains('Cool the store')),
        isTrue,
      );
    });
  });
}
