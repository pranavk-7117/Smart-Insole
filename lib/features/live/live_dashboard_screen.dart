import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/transports/insole_transport.dart';
import '../../domain/models/alert_event.dart';
import '../../domain/models/analytics_snapshot.dart';
import '../../domain/models/zone.dart';
import 'flri_gauge_painter.dart';
import 'foot_heatmap_painter.dart';

class LiveDashboardScreen extends ConsumerStatefulWidget {
  const LiveDashboardScreen({super.key});

  @override
  ConsumerState<LiveDashboardScreen> createState() =>
      _LiveDashboardScreenState();
}

class _LiveDashboardScreenState extends ConsumerState<LiveDashboardScreen> {
  HeatmapLayer _layer = HeatmapLayer.pressure;

  List<double> _layerIntensities(AnalyticsSnapshot snap) {
    switch (_layer) {
      case HeatmapLayer.pressure:
        return snap.relativeU
            .map((double u) => (u / 2.0).clamp(0.0, 1.0))
            .toList();
      case HeatmapLayer.exposure:
        return snap.pei60
            .map((double p) => (p / InsoleConstants.defaultE0).clamp(0.0, 1.0))
            .toList();
      case HeatmapLayer.arm:
        return snap.armA
            .map((double a) => (a / 100.0).clamp(0.0, 1.0))
            .toList();
      case HeatmapLayer.risk:
        return snap.zoneRiskRho
            .map((double r) => (r / 100.0).clamp(0.0, 1.0))
            .toList();
    }
  }

  ZoneId _activeHighlightZone(AnalyticsSnapshot snap) {
    if (_layer == HeatmapLayer.pressure) {
      int bestIdx = 0;
      for (int i = 1; i < 5; i++) {
        if (snap.relativeU[i] > snap.relativeU[bestIdx]) {
          bestIdx = i;
        }
      }
      return ZoneId.fromIndex(bestIdx);
    }
    return snap.worstZone;
  }

  @override
  Widget build(BuildContext context) {
    final LiveSessionState session = ref.watch(liveSessionProvider);
    final AppSettingsState settings = ref.watch(settingsProvider);
    final AnalyticsSnapshot? snap = session.latestSnapshot;
    final ThemeData theme = Theme.of(context);

    final bool connectedOrReplay =
        session.linkStatus.isConnected || session.isReplay;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Insole'),
        actions: <Widget>[
          if (session.isReplay)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: StatusChip(
                label: 'REPLAY ${session.replaySpeed.toStringAsFixed(0)}x',
                color: AppColors.secondaryIndigo,
                icon: Icons.play_circle_outline,
                onTap: () {
                  final double next = session.replaySpeed == 1.0
                      ? 2.0
                      : session.replaySpeed == 2.0
                      ? 4.0
                      : 1.0;
                  ref.read(liveSessionProvider.notifier).setReplaySpeed(next);
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _ConnectionBadge(link: session.linkStatus),
          ),
        ],
      ),
      body: snap == null && !connectedOrReplay
          ? _DisconnectedEmptyState(
              onConnectTap: () => context.go('/more/device'),
              onHistoryTap: () => context.go('/more/history'),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                if (session.bannerAlert != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _InAppAlertBanner(
                      alert: session.bannerAlert!,
                      onDismiss: () => ref
                          .read(liveSessionProvider.notifier)
                          .dismissBanner(),
                      onSnooze: () =>
                          ref.read(liveSessionProvider.notifier).snoozeAlerts(),
                      onBuzz: () =>
                          ref.read(liveSessionProvider.notifier).sendHaptic(),
                    ).animate().fadeIn().slideY(begin: -0.1, end: 0),
                  ),
                if (snap == null)
                  const GlassCard(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Column(
                          children: <Widget>[
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text('Waiting for first packet from ESP32...'),
                          ],
                        ),
                      ),
                    ),
                  )
                else ...<Widget>[
                  // Top status chips row
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      StatusChip(
                        label: snap.activity.label,
                        color: AppColors.primaryTeal,
                        icon: Icons.directions_walk,
                      ),
                      StatusChip(
                        label: settings.formatTemp(snap.tempC),
                        color: snap.warmthNotice
                            ? AppColors.riskModerate
                            : AppColors.secondaryIndigo,
                        icon: Icons.thermostat,
                      ),
                      StatusChip(
                        label: snap.wet == 1 ? 'Moisture' : 'Dry',
                        color: snap.wet == 1
                            ? AppColors.riskModerate
                            : AppColors.riskLow,
                        icon: Icons.water_drop_outlined,
                      ),
                      StatusChip(
                        label: 'Conf ${(snap.confidence * 100).round()}%',
                        color: snap.confidence >= 0.6
                            ? AppColors.riskLow
                            : AppColors.riskModerate,
                        icon: Icons.verified_outlined,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // FLRI Gauge Card
                  if (!ref.watch(calibrationProvider).isCalibrated) ...<Widget>[
                    GlassCard(
                      borderColor: AppColors.riskModerate.withValues(alpha: 0.6),
                      onTap: () => context.go('/more/calibration'),
                      child: const Row(
                        children: <Widget>[
                          Icon(Icons.tune, color: AppColors.riskModerate),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Uncalibrated (using defaults) — Tap to calibrate for your standing & walking baseline',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                          Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  GlassCard(
                    child: Center(
                      child: RepaintBoundary(
                        child: FlriGauge(
                          value: snap.flri,
                          worstZoneLabel:
                              snap.smoothedS.every((double s) => s < 0.05) &&
                                      snap.flri < 15
                                  ? 'None (Unloaded)'
                                  : snap.worstZone.label,
                          size: 210,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Foot Comfort + Steps / Cadence Row (50/50)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(
                          child: Builder(
                            builder: (BuildContext context) {
                              final double minBudget = snap.stressBudgetPct
                                  .reduce((double a, double b) => a < b ? a : b);
                              final Color comfortColor = minBudget >= 60
                                  ? AppColors.riskLow
                                  : minBudget >= 30
                                  ? AppColors.riskModerate
                                  : AppColors.riskHigh;
                              final String comfortNote = minBudget >= 60
                                  ? 'Healthy reserve'
                                  : minBudget >= 30
                                  ? 'Consider a short break'
                                  : 'Rest & offload';
                              return GlassCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Text(
                                      'Foot Comfort',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '${minBudget.round()}%',
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: comfortColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      comfortNote,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Text(
                                  'Steps / Cadence',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '${snap.stepCount} steps',
                                    style: theme.textTheme.titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${snap.cadenceSpm.round()} spm',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Foot Heatmap Card
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            Text(
                              'Plantar Heatmap',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SegmentedButton<bool>(
                              segments: const <ButtonSegment<bool>>[
                                ButtonSegment<bool>(
                                  value: true,
                                  label: Text('L'),
                                ),
                                ButtonSegment<bool>(
                                  value: false,
                                  label: Text('R'),
                                ),
                              ],
                              selected: <bool>{settings.config.isLeftFoot},
                              onSelectionChanged: (Set<bool> s) {
                                ref
                                    .read(settingsProvider.notifier)
                                    .update(
                                      settings.copyWith(
                                        config: settings.config.copyWith(
                                          isLeftFoot: s.first,
                                        ),
                                      ),
                                    );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: HeatmapLayer.values.map((HeatmapLayer l) {
                              final bool selected = _layer == l;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(l.label),
                                  selected: selected,
                                  onSelected: (_) => setState(() => _layer = l),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 300,
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 0.56,
                              child: FootHeatmap(
                                zoneIntensities: _layerIntensities(snap),
                                worstZone: _activeHighlightZone(snap),
                                copX: snap.copX,
                                copY: snap.copY,
                                copTrail: session.copTrail,
                                isLeftFoot: settings.config.isLeftFoot,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            Text(
                              snap.smoothedS[snap.worstZone.idx] < 0.05 &&
                                      snap.zoneRiskRho[snap.worstZone.idx] < 15
                                  ? 'No active pressure'
                                  : 'Peak: ${snap.worstZone.label} '
                                        '(ρ=${snap.zoneRiskRho[snap.worstZone.idx].round()})',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: () => ref
                                  .read(liveSessionProvider.notifier)
                                  .sendHaptic(),
                              icon: const Icon(Icons.vibration, size: 18),
                              label: const Text('Test Vibration'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _ConnectionBadge extends StatelessWidget {
  const _ConnectionBadge({required this.link});

  final LinkStatus link;

  @override
  Widget build(BuildContext context) {
    final (String text, Color color, IconData icon) = switch (link.state) {
      LinkState.connected => (
        '${link.packetsPerSec.toStringAsFixed(1)} Hz',
        AppColors.riskLow,
        Icons.sensors,
      ),
      LinkState.connecting || LinkState.reconnecting => (
        'Connecting',
        AppColors.riskModerate,
        Icons.sync,
      ),
      LinkState.scanning => (
        'Scanning',
        AppColors.secondaryIndigo,
        Icons.bluetooth_searching,
      ),
      LinkState.error => (
        'Link Error',
        AppColors.riskHigh,
        Icons.error_outline,
      ),
      LinkState.disconnected => ('Disconnected', Colors.grey, Icons.link_off),
    };
    return StatusChip(
      label: text,
      color: color,
      icon: icon,
      onTap: () => context.go('/more/device'),
    );
  }
}

class _DisconnectedEmptyState extends StatelessWidget {
  const _DisconnectedEmptyState({
    required this.onConnectTap,
    required this.onHistoryTap,
  });

  final VoidCallback onConnectTap;
  final VoidCallback onHistoryTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.bluetooth_searching_rounded,
                size: 56,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'No Smart Insole Connected',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Power on your ESP32 SmartInsole and connect over BLE ("SmartInsole") '
                'or Wi-Fi WebSocket ("smartinsole.local" / SoftAP 192.168.4.1). '
                'You can also import a previously exported session CSV in History.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onConnectTap,
                  icon: const Icon(Icons.link),
                  label: const Text('Connect to ESP32 Insole'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onHistoryTap,
                  icon: const Icon(Icons.history),
                  label: const Text('Import Session CSV for Replay'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InAppAlertBanner extends StatelessWidget {
  const _InAppAlertBanner({
    required this.alert,
    required this.onDismiss,
    required this.onSnooze,
    required this.onBuzz,
  });

  final AlertEvent alert;
  final VoidCallback onDismiss;
  final VoidCallback onSnooze;
  final VoidCallback onBuzz;

  @override
  Widget build(BuildContext context) {
    final Color color = switch (alert.severity) {
      AlertSeverity.warning => AppColors.riskHigh,
      AlertSeverity.advisory => AppColors.riskModerate,
      AlertSeverity.info => AppColors.secondaryIndigo,
    };
    return GlassCard(
      borderColor: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.warning_amber_rounded, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  alert.title,
                  style: TextStyle(fontWeight: FontWeight.w700, color: color),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: onDismiss,
              ),
            ],
          ),
          Text(alert.suggestedAction),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              TextButton(
                onPressed: onDismiss,
                child: const Text('Got it'),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: onSnooze,
                child: const Text('Pause 15m'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
