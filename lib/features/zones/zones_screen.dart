import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../domain/models/analytics_snapshot.dart';
import '../../domain/models/zone.dart';

class ZonesScreen extends ConsumerWidget {
  const ZonesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final LiveSessionState session = ref.watch(liveSessionProvider);
    final AnalyticsSnapshot? snap = session.latestSnapshot;
    final List<AnalyticsSnapshot> history = session.recentSnapshots;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Foot Areas')),
      body: snap == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.grid_view_rounded, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        'Waiting for insole connection',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Connect your Smart Insole to see live pressure, recovery, and comfort for each part of your foot.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: ZoneId.values.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int i) {
                final ZoneId zone = ZoneId.fromIndex(i);
                final double rho = snap.zoneRiskRho[i];
                final bool noLoad = snap.smoothedS[i] < 0.05 && rho < 15.0;
                final Color bandColor = noLoad
                    ? Colors.grey
                    : AppColors.riskBandColor(rho);
                final String stateLabel = noLoad
                    ? 'Resting'
                    : rho > 65
                        ? 'High Pressure'
                        : rho >= 35
                            ? 'Moderate'
                            : 'Comfortable';

                final List<FlSpot> spark = <FlSpot>[];
                final int startIdx = history.length > 30
                    ? history.length - 30
                    : 0;
                for (int k = startIdx; k < history.length; k++) {
                  spark.add(
                    FlSpot((k - startIdx).toDouble(), history[k].relativeU[i]),
                  );
                }
                if (spark.isEmpty) {
                  spark.add(FlSpot(0, snap.relativeU[i]));
                }

                return GlassCard(
                  onTap: () => context.go('/zones/${zone.idx}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              zone.label,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          StatusChip(
                            label: noLoad
                                ? stateLabel
                                : '$stateLabel • ${rho.round()}/100',
                            color: bandColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          SizedBox(
                            width: 110,
                            height: 40,
                            child: LineChart(
                              LineChartData(
                                minY: 0,
                                maxY: 2,
                                titlesData: const FlTitlesData(show: false),
                                gridData: const FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                lineBarsData: <LineChartBarData>[
                                  LineChartBarData(
                                    spots: spark,
                                    isCurved: true,
                                    color: bandColor,
                                    barWidth: 2,
                                    dotData: const FlDotData(show: false),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              children: <Widget>[
                                _MetricPill(
                                  'Pressure',
                                  '${(snap.smoothedS[i] * 100).round()}%',
                                ),
                                _MetricPill(
                                  'Recovery',
                                  '${snap.pri[i].round()}%',
                                ),
                                _MetricPill(
                                  'Share',
                                  '${snap.loadDistributionPct[i].round()}%',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Text(
                            'Comfort Reserve: ${snap.stressBudgetPct[i].round()}%',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: (snap.stressBudgetPct[i] / 100.0).clamp(
                                  0.0,
                                  1.0,
                                ),
                                minHeight: 8,
                                color: AppColors.primaryTeal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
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
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
