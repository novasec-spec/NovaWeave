import 'package:flutter_test/flutter_test.dart';
import 'package:nova_weave/features/crop_protection/risk_model.dart';

void main() {
  DayConditions day(String label, double t, double rh, double wet) =>
      DayConditions(
        label: label,
        tempC: t,
        humidityPct: rh,
        leafWetnessHours: wet,
      );

  group('BlightRiskModel.assess', () {
    test('is high when favourable for at least 10 hours', () {
      final r = BlightRiskModel.assess(day('d', 18, 95, 12));
      expect(r.favourable, isTrue);
      expect(r.level, RiskLevel.high);
    });

    test('is moderate between 5 and 10 favourable hours', () {
      final r = BlightRiskModel.assess(day('d', 18, 95, 6));
      expect(r.level, RiskLevel.moderate);
    });

    test('is low when temperature is outside the 10-25 °C window', () {
      final hot = BlightRiskModel.assess(day('d', 30, 98, 16));
      final cold = BlightRiskModel.assess(day('d', 5, 98, 16));
      expect(hot.level, RiskLevel.low);
      expect(cold.level, RiskLevel.low);
      expect(hot.favourableHours, 0);
    });

    test('is low when humidity is below 90 %', () {
      final r = BlightRiskModel.assess(day('d', 20, 80, 16));
      expect(r.favourable, isFalse);
      expect(r.level, RiskLevel.low);
    });

    test('clamps leaf wetness to 0..24 hours', () {
      final r = BlightRiskModel.assess(day('d', 20, 95, 40));
      expect(r.favourableHours, 24);
    });
  });

  group('BlightRiskModel.warnings', () {
    test('warns after sustained favourable days in the sample week', () {
      final forecast = BlightRiskModel.forecast(BlightRiskModel.sampleWeek);
      final warnings = BlightRiskModel.warnings(forecast);

      expect(
        warnings.any((w) => w.title.startsWith('3 days of favourable')),
        isTrue,
        reason: 'Mon-Wed are consecutive high-risk days in the sample week',
      );
      expect(
        warnings.any((w) => w.title.startsWith('High risk on Mon')),
        isTrue,
      );
    });

    test('does not warn for an isolated single moderate day', () {
      final forecast = BlightRiskModel.forecast([
        day('Mon', 18, 95, 6),
        day('Tue', 30, 50, 0),
      ]);
      expect(BlightRiskModel.warnings(forecast), isEmpty);
    });
  });
}
