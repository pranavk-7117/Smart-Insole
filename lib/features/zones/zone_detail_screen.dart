import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../domain/models/analytics_snapshot.dart';
import '../../domain/models/zone.dart';

enum _ZoneTimeWindow {
  fiveMin('5 min', 300),
  oneHour('1 h', 3600),
  session('Session', 999999);

  const _ZoneTimeWindow(this.label, this.seconds);
  final String label;
  final int seconds;
}

class ZoneDetailScreen extends ConsumerStatefulWidget {
  const ZoneDetailScreen({super.key, required this.zoneIndex});

  final int zoneIndex;

  @override
  ConsumerState<ZoneDetailScreen> createState() => _ZoneDetailScreenState();
}

class _ZoneDetailScreenState extends ConsumerState<ZoneDetailScreen> {
  _ZoneTimeWindow _window = _ZoneTimeWindow.fiveMin;

  @override
  Widget build(BuildContext context) {
    final ZoneId zone = ZoneId.fromIndex(widget.zoneIndex);
    final LiveSessionState session = ref.watch(liveSessionProvider);
    final List<AnalyticsSnapshot> all = session.recentSnapshots;
    final int count = _window.seconds >= all.length
        ? all.length
        : _window.seconds;
    final List<AnalyticsSnapshot> slice = count == 0
        ? <AnalyticsSnapshot>[]
        : all.sublist(all.length - count);

    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text('${zone.label} (${zone.code})')),
      body: slice.isEmpty
          ? const Center(child: Text('No samples recorded yet for this zone.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                SegmentedButton<_ZoneTimeWindow>(
                  segments: _ZoneTimeWindow.values
                      .map(
                        (_ZoneTimeWindow w) => ButtonSegment<_ZoneTimeWindow>(
                          value: w,
                          label: Text(w.label),
                        ),
                      )
                      .toList(),
                  selected: <_ZoneTimeWindow>{_window},
                  onSelectionChanged: (Set<_ZoneTimeWindow> s) =>
                      setState(() => _window = s.first),
                ),
                const SizedBox(height: 14),
                _ZoneLineChartCard(
                  title: 'Pressure vs. Your Normal',
                  subtitle:
                      '1.0 is your normal standing pressure; shaded green means gentle rest.',
                  maxY: 2.0,
                  spots: List<FlSpot>.generate(
                    slice.length,
                    (int i) =>
                        FlSpot(i.toDouble(), slice[i].relativeU[zone.idx]),
                  ),
                  lineColor: AppColors.primaryTeal,
                  recoveryThreshold: InsoleConstants.recoveryThresholdThetaR,
                ),
                const SizedBox(height: 12),
                _ZoneLineChartCard(
                  title: 'Area Load & Fatigue',
                  subtitle:
                      'Red shows current pressure risk; purple tracks built-up fatigue.',
                  maxY: 100.0,
                  spots: List<FlSpot>.generate(
                    slice.length,
                    (int i) =>
                        FlSpot(i.toDouble(), slice[i].zoneRiskRho[zone.idx]),
                  ),
                  secondarySpots: List<FlSpot>.generate(
                    slice.length,
                    (int i) => FlSpot(i.toDouble(), slice[i].armA[zone.idx]),
                  ),
                  lineColor: AppColors.riskHigh,
                  secondaryColor: AppColors.secondaryIndigo,
                ),
                const SizedBox(height: 12),
                _ZoneLineChartCard(
                  title: 'Comfort Reserve (%)',
                  subtitle:
                      'How much cushion this area has left before needing a brief break.',
                  maxY: 100.0,
                  spots: List<FlSpot>.generate(
                    slice.length,
                    (int i) => FlSpot(
                      i.toDouble(),
                      slice[i].stressBudgetPct[zone.idx],
                    ),
                  ),
                  lineColor: AppColors.riskLow,
                ),
                const SizedBox(height: 12),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Preventive Guidance',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(zone.suggestedOffloadAction),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _ZoneLineChartCard extends StatelessWidget {
  const _ZoneLineChartCard({
    required this.title,
    required this.maxY,
    required this.spots,
    required this.lineColor,
    this.subtitle,
    this.secondarySpots,
    this.secondaryColor,
    this.recoveryThreshold,
  });

  final String title;
  final String? subtitle;
  final double maxY;
  final List<FlSpot> spots;
  final Color lineColor;
  final List<FlSpot>? secondarySpots;
  final Color? secondaryColor;
  final double? recoveryThreshold;

  @override
  Widget build(BuildContext context) {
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
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 170,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxY,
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
                rangeAnnotations: recoveryThreshold == null
                    ? const RangeAnnotations()
                    : RangeAnnotations(
                        horizontalRangeAnnotations: <HorizontalRangeAnnotation>[
                          HorizontalRangeAnnotation(
                            y1: 0,
                            y2: recoveryThreshold!,
                            color: AppColors.riskLow.withValues(alpha: 0.12),
                          ),
                        ],
                      ),
                lineBarsData: <LineChartBarData>[
                  LineChartBarData(
                    spots: spots,
                    color: lineColor,
                    isCurved: true,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                  ),
                  if (secondarySpots != null)
                    LineChartBarData(
                      spots: secondarySpots!,
                      color: secondaryColor ?? AppColors.secondaryIndigo,
                      isCurved: true,
                      barWidth: 2,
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
