/// Weather-driven disease risk model.
///
/// Uses the general "favourable conditions" rule of thumb for foliar pathogens
/// such as late blight: sustained leaf wetness at roughly 10-25 °C with relative
/// humidity at or above 90 %. Transparent by design so extension officers can
/// audit and recalibrate the thresholds for their region.
library;

enum RiskLevel { low, moderate, high }

class DayConditions {
  const DayConditions({
    required this.label,
    required this.tempC,
    required this.humidityPct,
    required this.leafWetnessHours,
  });

  final String label;
  final double tempC;
  final double humidityPct;
  final double leafWetnessHours;
}

class DailyRisk {
  const DailyRisk({
    required this.conditions,
    required this.favourable,
    required this.favourableHours,
    required this.level,
  });

  final DayConditions conditions;
  final bool favourable;
  final double favourableHours;
  final RiskLevel level;
}

class EarlyWarning {
  const EarlyWarning({
    required this.title,
    required this.detail,
    required this.level,
  });

  final String title;
  final String detail;
  final RiskLevel level;
}

abstract final class BlightRiskModel {
  static const double minTempC = 10;
  static const double maxTempC = 25;
  static const double minHumidityPct = 90;

  /// Hours of favourable wetness required for each risk tier.
  static const double moderateHours = 5;
  static const double highHours = 10;

  /// Consecutive days at or above moderate that trigger a warning.
  static const int sustainedDays = 2;

  static bool isFavourable(DayConditions d) =>
      d.tempC >= minTempC &&
      d.tempC <= maxTempC &&
      d.humidityPct >= minHumidityPct;

  static DailyRisk assess(DayConditions d) {
    final favourable = isFavourable(d);
    final hours = favourable ? d.leafWetnessHours.clamp(0, 24).toDouble() : 0.0;
    final RiskLevel level;
    if (hours >= highHours) {
      level = RiskLevel.high;
    } else if (hours >= moderateHours) {
      level = RiskLevel.moderate;
    } else {
      level = RiskLevel.low;
    }
    return DailyRisk(
      conditions: d,
      favourable: favourable,
      favourableHours: hours,
      level: level,
    );
  }

  static List<DailyRisk> forecast(List<DayConditions> days) =>
      days.map(assess).toList();

  static List<EarlyWarning> warnings(List<DailyRisk> forecast) {
    final warnings = <EarlyWarning>[];

    var run = <DailyRisk>[];
    void flush() {
      if (run.length >= sustainedDays) {
        final worst = run.any((d) => d.level == RiskLevel.high)
            ? RiskLevel.high
            : RiskLevel.moderate;
        warnings.add(
          EarlyWarning(
            title: '${run.length} days of favourable disease weather',
            detail:
                '${run.first.conditions.label} to ${run.last.conditions.label}. '
                'Scout fields now and consider preventive measures.',
            level: worst,
          ),
        );
      }
      run = <DailyRisk>[];
    }

    for (final day in forecast) {
      if (day.level == RiskLevel.low) {
        flush();
      } else {
        run.add(day);
      }
    }
    flush();

    final firstHigh = forecast
        .where((d) => d.level == RiskLevel.high)
        .firstOrNull;
    if (firstHigh != null) {
      warnings.add(
        EarlyWarning(
          title: 'High risk on ${firstHigh.conditions.label}',
          detail:
              '${firstHigh.favourableHours.toStringAsFixed(0)} favourable wetness hours expected.',
          level: RiskLevel.high,
        ),
      );
    }
    return warnings;
  }

  /// Sample 7-day outlook used by the demo. Replace with a real weather feed.
  static const List<DayConditions> sampleWeek = [
    DayConditions(
      label: 'Mon',
      tempC: 16,
      humidityPct: 95,
      leafWetnessHours: 14,
    ),
    DayConditions(
      label: 'Tue',
      tempC: 18,
      humidityPct: 96,
      leafWetnessHours: 13,
    ),
    DayConditions(
      label: 'Wed',
      tempC: 21,
      humidityPct: 92,
      leafWetnessHours: 10,
    ),
    DayConditions(
      label: 'Thu',
      tempC: 24,
      humidityPct: 85,
      leafWetnessHours: 6,
    ),
    DayConditions(
      label: 'Fri',
      tempC: 27,
      humidityPct: 70,
      leafWetnessHours: 2,
    ),
    DayConditions(
      label: 'Sat',
      tempC: 22,
      humidityPct: 88,
      leafWetnessHours: 9,
    ),
    DayConditions(
      label: 'Sun',
      tempC: 19,
      humidityPct: 94,
      leafWetnessHours: 12,
    ),
  ];
}
