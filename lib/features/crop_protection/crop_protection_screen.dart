import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/widgets/common.dart';
import 'diagnosis_engine.dart';
import 'knowledge_base.dart';
import 'risk_model.dart';

class CropProtectionScreen extends StatelessWidget {
  const CropProtectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('AI Crop Protection'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.biotech_outlined), text: 'Diagnose'),
              Tab(
                icon: Icon(Icons.thunderstorm_outlined),
                text: 'Risk & warnings',
              ),
            ],
          ),
        ),
        body: const TabBarView(children: [_DiagnoseTab(), _RiskTab()]),
      ),
    );
  }
}

class _DiagnoseTab extends StatefulWidget {
  const _DiagnoseTab();

  @override
  State<_DiagnoseTab> createState() => _DiagnoseTabState();
}

class _DiagnoseTabState extends State<_DiagnoseTab> {
  String _crop = supportedCrops.first;
  final Set<String> _observed = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final results = diagnose(crop: _crop, observed: _observed);

    return PageList(
      children: [
        const InfoBanner(
          icon: Icons.health_and_safety_outlined,
          message:
              'Decision support only. Results come from a transparent rule-based '
              'knowledge base and do not replace an expert diagnosis.',
        ),
        SectionCard(
          title: 'Crop',
          icon: Icons.grass,
          child: DropdownButtonFormField<String>(
            initialValue: _crop,
            items: [
              for (final crop in supportedCrops)
                DropdownMenuItem(value: crop, child: Text(crop)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _crop = value);
            },
          ),
        ),
        SectionCard(
          title: 'What do you see?',
          icon: Icons.checklist,
          trailing: _observed.isEmpty
              ? null
              : TextButton(
                  onPressed: () => setState(_observed.clear),
                  child: const Text('Clear'),
                ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in symptomLabels.entries)
                FilterChip(
                  label: Text(entry.value),
                  selected: _observed.contains(entry.key),
                  onSelected: (on) => setState(() {
                    if (on) {
                      _observed.add(entry.key);
                    } else {
                      _observed.remove(entry.key);
                    }
                  }),
                ),
            ],
          ),
        ),
        if (_observed.isEmpty)
          const SectionCard(
            child: EmptyState(
              icon: Icons.touch_app_outlined,
              message: 'Select the symptoms you observe to see likely causes.',
            ),
          )
        else if (results.isEmpty)
          const SectionCard(
            child: EmptyState(
              icon: Icons.search_off,
              message:
                  'No known threat matches these symptoms for this crop. '
                  'Consider a lab test or an expert visit.',
            ),
          )
        else
          for (final result in results)
            _DiagnosisCard(result: result, theme: theme),
      ],
    );
  }
}

class _DiagnosisCard extends StatelessWidget {
  const _DiagnosisCard({required this.result, required this.theme});

  final DiagnosisResult result;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (result.confidence) {
      MatchConfidence.strong => ('Strong match', theme.colorScheme.primary),
      MatchConfidence.possible => ('Possible', theme.colorScheme.tertiary),
      MatchConfidence.weak => (
        'Weak: gather more evidence',
        theme.colorScheme.outline,
      ),
    };
    final kindLabel = result.threat.kind == ThreatKind.disease
        ? 'Disease'
        : 'Pest';

    return SectionCard(
      icon: result.threat.kind == ThreatKind.disease
          ? Icons.coronavirus_outlined
          : Icons.bug_report_outlined,
      title: result.threat.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Chip(label: Text(kindLabel)),
              const SizedBox(width: 8),
              Text(
                '$label · ${(result.score * 100).round()}%',
                style: theme.textTheme.labelLarge?.copyWith(color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: result.score, color: color),
          const SizedBox(height: 12),
          Text(
            'Matched: ${result.matched.map((s) => symptomLabels[s]).join('; ')}',
          ),
          if (result.missing.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Also check for: ${result.missing.map((s) => symptomLabels[s]).join('; ')}',
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 12),
          Text('Recommended management', style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          for (final step in result.threat.management)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('• $step'),
            ),
        ],
      ),
    );
  }
}

class _RiskTab extends StatefulWidget {
  const _RiskTab();

  @override
  State<_RiskTab> createState() => _RiskTabState();
}

class _RiskTabState extends State<_RiskTab> {
  double _temp = 18;
  double _humidity = 92;
  double _wetness = 12;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = BlightRiskModel.assess(
      DayConditions(
        label: 'Now',
        tempC: _temp,
        humidityPct: _humidity,
        leafWetnessHours: _wetness,
      ),
    );
    final forecast = BlightRiskModel.forecast(BlightRiskModel.sampleWeek);
    final warnings = BlightRiskModel.warnings(forecast);

    return PageList(
      children: [
        SectionCard(
          title: 'Current risk',
          icon: Icons.thunderstorm_outlined,
          trailing: _RiskChip(level: now.level),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SliderRow(
                label: 'Temperature',
                value: _temp,
                unit: '°C',
                min: 0,
                max: 40,
                onChanged: (v) => setState(() => _temp = v),
              ),
              _SliderRow(
                label: 'Relative humidity',
                value: _humidity,
                unit: '%',
                min: 0,
                max: 100,
                onChanged: (v) => setState(() => _humidity = v),
              ),
              _SliderRow(
                label: 'Leaf wetness',
                value: _wetness,
                unit: 'h/day',
                min: 0,
                max: 24,
                onChanged: (v) => setState(() => _wetness = v),
              ),
              const SizedBox(height: 4),
              Text(
                now.favourable
                    ? 'Conditions favour the pathogen (10–25 °C, RH ≥ 90 %).'
                    : 'Conditions are currently not favourable for this pathogen group.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        if (warnings.isEmpty)
          const SectionCard(
            title: 'Early warnings',
            icon: Icons.notifications_none,
            child: Text('No warnings for the next 7 days.'),
          )
        else
          SectionCard(
            title: 'Early warnings',
            icon: Icons.notification_important_outlined,
            child: Column(
              children: [
                for (final w in warnings)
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
          title: '7-day outlook (sample forecast)',
          icon: Icons.bar_chart,
          child: SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                maxY: 24,
                gridData: const FlGridData(drawVerticalLine: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 28),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= forecast.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            forecast[i].conditions.label,
                            style: theme.textTheme.labelSmall,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < forecast.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: forecast[i].favourableHours,
                          width: 18,
                          borderRadius: BorderRadius.circular(4),
                          color: _colorFor(theme, forecast[i].level),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
        const InfoBanner(
          message:
              'Bars show favourable leaf-wetness hours per day. Sample data is used '
              'for the demo; connect a local weather feed for live alerts.',
        ),
      ],
    );
  }

  static Color _colorFor(ThemeData theme, RiskLevel level) => switch (level) {
    RiskLevel.high => theme.colorScheme.error,
    RiskLevel.moderate => theme.colorScheme.tertiary,
    RiskLevel.low => theme.colorScheme.primary,
  };
}

class _RiskChip extends StatelessWidget {
  const _RiskChip({required this.level});

  final RiskLevel level;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (label, bg, fg) = switch (level) {
      RiskLevel.high => (
        'High',
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      RiskLevel.moderate => (
        'Moderate',
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      RiskLevel.low => (
        'Low',
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
    };
    return Chip(
      label: Text(label),
      backgroundColor: bg,
      labelStyle: TextStyle(color: fg),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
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
