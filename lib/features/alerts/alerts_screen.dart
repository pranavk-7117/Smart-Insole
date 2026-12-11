import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../domain/models/alert_event.dart';
import '../../domain/models/analytics_snapshot.dart';
import '../../domain/models/zone.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  AlertSeverity? _severityFilter;
  ZoneId? _zoneFilter;
  DateTimeRange? _dateRange;

  @override
  Widget build(BuildContext context) {
    final LiveSessionState session = ref.watch(liveSessionProvider);
    final ThemeData theme = Theme.of(context);
    final DateFormat fmt = DateFormat('MMM d, HH:mm:ss');

    final List<AlertEvent> filtered = session.activeAlerts.where((
      AlertEvent e,
    ) {
      if (_severityFilter != null && e.severity != _severityFilter) {
        return false;
      }
      if (_zoneFilter != null && e.zone != _zoneFilter) return false;
      if (_dateRange != null) {
        if (e.timestamp.isBefore(_dateRange!.start) ||
            e.timestamp.isAfter(_dateRange!.end.add(const Duration(days: 1)))) {
          return false;
        }
      }
      return true;
    }).toList();

    final int unackCount =
        session.activeAlerts.where((AlertEvent e) => !e.acknowledged).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: <Widget>[
          if (unackCount > 0)
            TextButton.icon(
              onPressed: () {
                ref.read(liveSessionProvider.notifier).acknowledgeAllAlerts();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All alerts marked as read.')),
                );
              },
              icon: const Icon(Icons.done_all, size: 18),
              label: const Text('Mark all read'),
            ),
          TextButton.icon(
            onPressed: () {
              ref.read(liveSessionProvider.notifier).snoozeAlerts();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Alerts paused for 15 minutes.'),
                ),
              );
            },
            icon: const Icon(Icons.pause_circle_outline, size: 18),
            label: const Text('Pause 15m'),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          // Filter bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: <Widget>[
                FilterChip(
                  label: Text(_severityFilter?.label ?? 'All Severities'),
                  selected: _severityFilter != null,
                  onSelected: (_) {
                    setState(() {
                      if (_severityFilter == null) {
                        _severityFilter = AlertSeverity.warning;
                      } else if (_severityFilter == AlertSeverity.warning) {
                        _severityFilter = AlertSeverity.advisory;
                      } else if (_severityFilter == AlertSeverity.advisory) {
                        _severityFilter = AlertSeverity.info;
                      } else {
                        _severityFilter = null;
                      }
                    });
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(_zoneFilter?.code ?? 'All Zones'),
                  selected: _zoneFilter != null,
                  onSelected: (_) {
                    setState(() {
                      if (_zoneFilter == null) {
                        _zoneFilter = ZoneId.bt;
                      } else {
                        final int next = _zoneFilter!.idx + 1;
                        _zoneFilter = next >= 5 ? null : ZoneId.fromIndex(next);
                      }
                    });
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(
                    _dateRange == null
                        ? 'Any Date'
                        : '${_dateRange!.start.month}/${_dateRange!.start.day}',
                  ),
                  selected: _dateRange != null,
                  onSelected: (_) async {
                    if (_dateRange != null) {
                      setState(() => _dateRange = null);
                      return;
                    }
                    final DateTimeRange? picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2025),
                      lastDate: DateTime.now().add(const Duration(days: 1)),
                    );
                    if (picked != null) {
                      setState(() => _dateRange = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: GlassCard(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.notifications_none_rounded,
                              size: 48,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No alerts recorded',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Preventive offloading prompts will appear here when sustained load or context thresholds are reached.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (BuildContext context, int i) {
                      final AlertEvent alert = filtered[i];
                      final Color sevColor = switch (alert.severity) {
                        AlertSeverity.warning => AppColors.riskHigh,
                        AlertSeverity.advisory => AppColors.riskModerate,
                        AlertSeverity.info => AppColors.secondaryIndigo,
                      };
                      return GlassCard(
                        borderColor: alert.acknowledged
                            ? null
                            : sevColor.withValues(alpha: 0.6),
                        onTap: () => _showAlertDetail(
                          context,
                          alert,
                          session.recentSnapshots,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                StatusChip(
                                  label: alert.severity.label,
                                  color: sevColor,
                                ),
                                if (alert.zone != null) ...<Widget>[
                                  const SizedBox(width: 6),
                                  StatusChip(
                                    label: alert.zone!.code,
                                    color: AppColors.primaryTeal,
                                  ),
                                ],
                                const Spacer(),
                                Text(
                                  fmt.format(alert.timestamp),
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              alert.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              alert.message,
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              alert.suggestedAction,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (!alert.acknowledged) ...<Widget>[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => ref
                                      .read(liveSessionProvider.notifier)
                                      .acknowledgeAlert(alert.id),
                                  icon: const Icon(Icons.check, size: 16),
                                  label: const Text('Got it'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showAlertDetail(
    BuildContext context,
    AlertEvent alert,
    List<AnalyticsSnapshot> recent,
  ) {
    final int eventMs = alert.timestamp.millisecondsSinceEpoch;
    final List<AnalyticsSnapshot> window = recent
        .where(
          (AnalyticsSnapshot s) => (s.timestampMs - eventMs).abs() <= 180000,
        )
        .toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                alert.title,
                style: Theme.of(
                  ctx,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'FLRI: ${alert.flri.round()} • '
                'PTR: ${alert.ptrMinutes.isInfinite ? "Stable" : "${alert.ptrMinutes.round()} min"} • '
                'Activity: ${alert.activity.label}',
              ),
              const SizedBox(height: 12),
              Text(alert.suggestedAction),
              const SizedBox(height: 16),
              if (window.isNotEmpty) ...<Widget>[
                const Text(
                  'FLRI around event (±3 min)',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 140,
                  child: LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: 100,
                      gridData: const FlGridData(show: true),
                      borderData: FlBorderData(show: false),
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
                      lineBarsData: <LineChartBarData>[
                        LineChartBarData(
                          spots: List<FlSpot>.generate(
                            window.length,
                            (int idx) =>
                                FlSpot(idx.toDouble(), window[idx].flri),
                          ),
                          color: AppColors.riskHigh,
                          isCurved: true,
                          barWidth: 2.5,
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ref.read(liveSessionProvider.notifier).snoozeAlerts();
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.pause_circle_outline),
                      label: const Text('Pause 15m'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        ref
                            .read(liveSessionProvider.notifier)
                            .acknowledgeAlert(alert.id);
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.check),
                      label: const Text('Got it'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
