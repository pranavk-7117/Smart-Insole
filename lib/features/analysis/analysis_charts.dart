import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../domain/models/activity_state.dart';
import '../../domain/models/analytics_snapshot.dart';
import '../../domain/models/session_summary.dart';
import '../../domain/models/zone.dart';
import '../../domain/pipeline/insights_generator.dart';

/// Reusable Analysis dashboard view used by both [AnalysisScreen] (live)
/// and [SessionDetailScreen] (persisted history).
class AnalysisBody extends StatelessWidget {
  const AnalysisBody({
    super.key,
    required this.snapshots,
    required this.summary,
    required this.dailyPeakFlri,
    this.isLeftFoot = false,
  });

  final List<AnalyticsSnapshot> snapshots;
  final SessionSummary summary;
  final Map<DateTime, double> dailyPeakFlri;
  final bool isLeftFoot;

  @override
  Widget build(BuildContext context) {
    if (snapshots.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No telemetry samples available for analysis yet.'),
        ),
      );
    }

    final AnalyticsSnapshot last = snapshots.last;
    final ThemeData theme = Theme.of(context);

    // Activity breakdown seconds
    int restS = 0;
    int standS = 0;
    int walkS = 0;
    double standPriSum = 0;
    for (final AnalyticsSnapshot s in snapshots) {
      switch (s.activity) {
        case ActivityState.rest:
          restS++;
        case ActivityState.stand:
          standS++;
          standPriSum += s.pri.reduce((double a, double b) => a + b) / 5.0;
        case ActivityState.walk:
          walkS++;
      }
    }
    final double avgPriStand = standS > 0 ? standPriSum / standS : 100.0;

    final List<String> insights = InsightsGenerator.generate(
      summary: summary,
      peiSharePct: last.peiSharePct,
      standMinutes: standS / 60.0,
      avgPriStand: avgPriStand,
      warmthNoticed: snapshots.any((AnalyticsSnapshot s) => s.warmthNotice),
      moistureNoticed: snapshots.any((AnalyticsSnapshot s) => s.moistureNotice),
    );

    // Temp vs total pressure correlation
    final List<double> temps = snapshots
        .map((AnalyticsSnapshot s) => s.tempC)
        .toList();
    final List<double> totalPress = snapshots
        .map(
          (AnalyticsSnapshot s) =>
              s.smoothedS.fold(0.0, (double a, double b) => a + b),
        )
        .toList();
    final double corr = _pearsonCorrelation(temps, totalPress);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: <Widget>[
        // Summary Stats Grid
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'How Your Feet Did',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'A simple overview of your foot comfort, activity, and busiest area.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 10,
                children: <Widget>[
                  _StatTile('Avg Load', '${summary.meanFlri.round()} / 100'),
                  _StatTile('Peak Load', '${summary.peakFlri.round()} / 100'),
                  _StatTile('Busiest Area', summary.peakZone.label),
                  _StatTile('Recovery', '${summary.avgPri.round()}%'),
                  _StatTile(
                    'Steps / Pace',
                    '${summary.totalSteps} • ${summary.avgCadenceSpm.round()}/min',
                  ),
                  _StatTile('Alerts', '${summary.alertCount}'),
                  if (summary.flriDeltaVsPrevious != null)
                    _StatTile(
                      'vs Last Session',
                      '${summary.flriDeltaVsPrevious! >= 0 ? '+' : ''}'
                          '${summary.flriDeltaVsPrevious!.toStringAsFixed(1)}',
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Plain-language Insights
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'What This Means for You',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ...insights.map(
                (String line) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(
                        Icons.lightbulb_outline,
                        size: 18,
                        color: AppColors.primaryTeal,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(line)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // FLRI Trend with band shading
        _FlriTrendCard(snapshots: snapshots),
        const SizedBox(height: 12),

        // Stacked Exposure per Zone per Hour
        _StackedHourlyExposureCard(snapshots: snapshots),
        const SizedBox(height: 12),

        // Zone Radar Chart (rho, ARM, PEI share, 1-PRI, 1-SB)
        _ZoneRadarCard(snapshot: last),
        const SizedBox(height: 12),

        // Load distribution donut + Activity breakdown donut
        Row(
          children: <Widget>[
            Expanded(
              child: _DonutCard(
                title: 'Load Distribution',
                items: List<_DonutSlice>.generate(5, (int i) {
                  final ZoneId z = ZoneId.fromIndex(i);
                  return _DonutSlice(
                    label: z.code,
                    value: last.loadDistributionPct[i],
                    color: AppColors.heatmapRamp[i],
                  );
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _DonutCard(
                title: 'Activity Breakdown',
                items: <_DonutSlice>[
                  _DonutSlice(
                    label: 'Rest',
                    value: restS / 60.0,
                    color: AppColors.riskLow,
                  ),
                  _DonutSlice(
                    label: 'Stand',
                    value: standS / 60.0,
                    color: AppColors.riskModerate,
                  ),
                  _DonutSlice(
                    label: 'Walk',
                    value: walkS / 60.0,
                    color: AppColors.secondaryIndigo,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Forefoot:Rearfoot & Medial:Lateral gauges
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Weight Balance',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Shows if your weight leans more toward your toes or heel, and inner or outer edge.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              _RatioBar(
                label: 'Forefoot : Rearfoot',
                ratio: last.forefootRearfootRatio,
                leftLabel: 'Rearfoot',
                rightLabel: 'Forefoot',
              ),
              const SizedBox(height: 10),
              _RatioBar(
                label: 'Medial : Lateral',
                ratio: last.medialLateralRatio,
                leftLabel: 'Lateral',
                rightLabel: 'Medial',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // COP Path Density Map + Risk-Time Histogram
        Row(
          children: <Widget>[
            Expanded(
              child: _CopDensityCard(
                snapshots: snapshots,
                isLeftFoot: isLeftFoot,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _RiskTimeHistogramCard(summary: summary)),
          ],
        ),
        const SizedBox(height: 12),

        // Temperature vs Total Pressure
        _TempVsPressureCard(
          temps: temps,
          totalPressures: totalPress,
          correlationR: corr,
        ),
        const SizedBox(height: 12),

        // Calendar Heatmap of Daily Peak FLRI
        _CalendarHeatmapCard(dailyPeakFlri: dailyPeakFlri),
      ],
    );
  }

  static double _pearsonCorrelation(List<double> xs, List<double> ys) {
    if (xs.length < 2 || xs.length != ys.length) return 0.0;
    final double meanX = xs.reduce((double a, double b) => a + b) / xs.length;
    final double meanY = ys.reduce((double a, double b) => a + b) / ys.length;
    double num = 0.0;
    double denX = 0.0;
    double denY = 0.0;
    for (int i = 0; i < xs.length; i++) {
      final double dx = xs[i] - meanX;
      final double dy = ys[i] - meanY;
      num += dx * dy;
      denX += dx * dx;
      denY += dy * dy;
    }
    final double denom = math.sqrt(denX * denY);
    if (denom <= 1e-9) return 0.0;
    return (num / denom).clamp(-1.0, 1.0);
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _FlriTrendCard extends StatelessWidget {
  const _FlriTrendCard({required this.snapshots});
  final List<AnalyticsSnapshot> snapshots;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Foot Load Over Time',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Green = Comfortable, Amber = Moderate, Red = High pressure.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 170,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 100,
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                titlesData: const FlTitlesData(
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                rangeAnnotations: RangeAnnotations(
                  horizontalRangeAnnotations: <HorizontalRangeAnnotation>[
                    HorizontalRangeAnnotation(
                      y1: 0,
                      y2: 35,
                      color: AppColors.riskLow.withValues(alpha: 0.08),
                    ),
                    HorizontalRangeAnnotation(
                      y1: 35,
                      y2: 65,
                      color: AppColors.riskModerate.withValues(alpha: 0.08),
                    ),
                    HorizontalRangeAnnotation(
                      y1: 65,
                      y2: 100,
                      color: AppColors.riskHigh.withValues(alpha: 0.08),
                    ),
                  ],
                ),
                lineBarsData: <LineChartBarData>[
                  LineChartBarData(
                    spots: List<FlSpot>.generate(
                      snapshots.length,
                      (int i) => FlSpot(i.toDouble(), snapshots[i].flri),
                    ),
                    isCurved: true,
                    color: AppColors.primaryTeal,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StackedHourlyExposureCard extends StatelessWidget {
  const _StackedHourlyExposureCard({required this.snapshots});
  final List<AnalyticsSnapshot> snapshots;

  @override
  Widget build(BuildContext context) {
    final Map<int, List<double>> byHour = <int, List<double>>{};
    for (final AnalyticsSnapshot s in snapshots) {
      final int hour = DateTime.fromMillisecondsSinceEpoch(s.timestampMs).hour;
      byHour.putIfAbsent(hour, () => List<double>.filled(5, 0.0));
      for (int i = 0; i < 5; i++) {
        byHour[hour]![i] += s.exposureRateE[i] / 60.0;
      }
    }
    final List<int> hours = byHour.keys.toList()..sort();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Hourly Pressure by Foot Area',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Shows which hours and areas carried the most cumulative load.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (double v, _) => Text(
                        '${v.toInt()}h',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                ),
                barGroups: hours.map((int h) {
                  double running = 0.0;
                  final List<BarChartRodStackItem> stacks =
                      <BarChartRodStackItem>[];
                  for (int i = 0; i < 5; i++) {
                    final double val = byHour[h]![i];
                    stacks.add(
                      BarChartRodStackItem(
                        running,
                        running + val,
                        AppColors.heatmapRamp[i],
                      ),
                    );
                    running += val;
                  }
                  return BarChartGroupData(
                    x: h,
                    barRods: <BarChartRodData>[
                      BarChartRodData(
                        toY: running,
                        width: 16,
                        rodStackItems: stacks,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoneRadarCard extends StatelessWidget {
  const _ZoneRadarCard({required this.snapshot});
  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final int worst = snapshot.worstZone.idx;
    final List<double> entries = <double>[
      snapshot.zoneRiskRho[worst],
      snapshot.armA[worst],
      snapshot.peiSharePct[worst],
      100.0 - snapshot.pri[worst],
      100.0 - snapshot.stressBudgetPct[worst],
    ];
    const List<String> titles = <String>[
      'Risk',
      'Fatigue',
      'Share',
      'Strain',
      'Used',
    ];

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Busiest Area Profile (${snapshot.worstZone.label})',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Smaller shape means lower strain on your ${snapshot.worstZone.label.toLowerCase()}.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 200,
            child: RadarChart(
              RadarChartData(
                radarShape: RadarShape.polygon,
                tickCount: 3,
                ticksTextStyle: const TextStyle(
                  fontSize: 9,
                  color: Colors.grey,
                ),
                getTitle: (int index, _) =>
                    RadarChartTitle(text: titles[index]),
                dataSets: <RadarDataSet>[
                  RadarDataSet(
                    fillColor: AppColors.primaryTeal.withValues(alpha: 0.28),
                    borderColor: AppColors.primaryTeal,
                    borderWidth: 2,
                    dataEntries: entries
                        .map((double v) => RadarEntry(value: v.clamp(0, 100)))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutSlice {
  const _DonutSlice({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

class _DonutCard extends StatelessWidget {
  const _DonutCard({required this.title, required this.items});
  final String title;
  final List<_DonutSlice> items;

  @override
  Widget build(BuildContext context) {
    final double total = items.fold(
      0.0,
      (double a, _DonutSlice b) => a + b.value,
    );
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 24,
                sectionsSpace: 2,
                sections: total <= 1e-6
                    ? <PieChartSectionData>[
                        PieChartSectionData(
                          value: 1,
                          color: Colors.grey.withValues(alpha: 0.3),
                          title: '',
                          radius: 24,
                        ),
                      ]
                    : items
                          .map(
                            (_DonutSlice s) => PieChartSectionData(
                              value: math.max(0.01, s.value),
                              color: s.color,
                              title: s.label,
                              radius: 26,
                              titleStyle: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          )
                          .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatioBar extends StatelessWidget {
  const _RatioBar({
    required this.label,
    required this.ratio,
    required this.leftLabel,
    required this.rightLabel,
  });

  final String label;
  final double ratio;
  final String leftLabel;
  final String rightLabel;

  @override
  Widget build(BuildContext context) {
    // ratio = right / left => rightFrac = ratio / (1 + ratio)
    final double rightFrac = (ratio / (1.0 + ratio)).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(ratio.toStringAsFixed(2)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: rightFrac,
            minHeight: 10,
            backgroundColor: AppColors.secondaryIndigo.withValues(alpha: 0.25),
            color: AppColors.primaryTeal,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(leftLabel, style: Theme.of(context).textTheme.labelSmall),
            Text(rightLabel, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ],
    );
  }
}

class _CopDensityCard extends StatelessWidget {
  const _CopDensityCard({required this.snapshots, required this.isLeftFoot});
  final List<AnalyticsSnapshot> snapshots;
  final bool isLeftFoot;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Weight Center Map',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Where your balance rested most.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: CustomPaint(
              size: const Size(double.infinity, 120),
              painter: _CopDensityPainter(snapshots: snapshots),
            ),
          ),
        ],
      ),
    );
  }
}

class _CopDensityPainter extends CustomPainter {
  _CopDensityPainter({required this.snapshots});
  final List<AnalyticsSnapshot> snapshots;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint bg = Paint()..color = Colors.grey.withValues(alpha: 0.12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)),
      bg,
    );
    final Paint dot = Paint()
      ..color = AppColors.primaryTeal.withValues(alpha: 0.28);
    for (final AnalyticsSnapshot s in snapshots) {
      final Offset p = Offset(
        s.copX.clamp(0.0, 1.0) * size.width,
        (1.0 - s.copY.clamp(0.0, 1.0)) * size.height,
      );
      canvas.drawCircle(p, 4, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _CopDensityPainter oldDelegate) =>
      oldDelegate.snapshots.length != snapshots.length;
}

class _RiskTimeHistogramCard extends StatelessWidget {
  const _RiskTimeHistogramCard({required this.summary});
  final SessionSummary summary;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Time in Each Zone (min)',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Minutes spent in Low, Moderate, and High load.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (double v, _) {
                        const List<String> labels = <String>[
                          'Low',
                          'Mod',
                          'High',
                        ];
                        final int idx = v.toInt().clamp(0, 2);
                        return Text(
                          labels[idx],
                          style: const TextStyle(fontSize: 10),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: <BarChartGroupData>[
                  BarChartGroupData(
                    x: 0,
                    barRods: <BarChartRodData>[
                      BarChartRodData(
                        toY: summary.minutesLow,
                        color: AppColors.riskLow,
                        width: 18,
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: <BarChartRodData>[
                      BarChartRodData(
                        toY: summary.minutesModerate,
                        color: AppColors.riskModerate,
                        width: 18,
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 2,
                    barRods: <BarChartRodData>[
                      BarChartRodData(
                        toY: summary.minutesHigh,
                        color: AppColors.riskHigh,
                        width: 18,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TempVsPressureCard extends StatelessWidget {
  const _TempVsPressureCard({
    required this.temps,
    required this.totalPressures,
    required this.correlationR,
  });

  final List<double> temps;
  final List<double> totalPressures;
  final double correlationR;

  @override
  Widget build(BuildContext context) {
    final List<ScatterSpot> spots = <ScatterSpot>[];
    final int step = math.max(1, temps.length ~/ 60);
    for (int i = 0; i < temps.length; i += step) {
      spots.add(ScatterSpot(totalPressures[i], temps[i]));
    }
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Warmth vs. Pressure',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'r = ${correlationR.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.secondaryIndigo,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 140,
            child: ScatterChart(
              ScatterChartData(
                scatterSpots: spots,
                gridData: const FlGridData(show: true),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarHeatmapCard extends StatelessWidget {
  const _CalendarHeatmapCard({required this.dailyPeakFlri});
  final Map<DateTime, double> dailyPeakFlri;

  @override
  Widget build(BuildContext context) {
    final DateTime today = DateTime.now();
    final List<DateTime> days = List<DateTime>.generate(28, (int i) {
      final DateTime d = today.subtract(Duration(days: 27 - i));
      return DateTime(d.year, d.month, d.day);
    });

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '28-Day Peak Comfort Calendar',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Daily highest foot load over the past 4 weeks.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: days.map((DateTime day) {
              final double? peak = dailyPeakFlri[day];
              final Color c = peak == null
                  ? Theme.of(context).colorScheme.surfaceContainerHighest
                  : AppColors.riskBandColor(peak);
              return Tooltip(
                message:
                    '${day.month}/${day.day}: ${peak == null ? "No data" : "Peak ${peak.round()}"}',
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: c.withValues(alpha: peak == null ? 0.5 : 0.85),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
