import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import '../../domain/models/analytics_snapshot.dart';
import '../../domain/models/session_summary.dart';
import '../../domain/models/zone.dart';
import 'analysis_charts.dart';

class AnalysisScreen extends ConsumerWidget {
  const AnalysisScreen({super.key});

  static SessionSummary buildSummaryFromSnapshots({
    required int sessionId,
    required List<AnalyticsSnapshot> snapshots,
    required int alertCount,
    double? previousMeanFlri,
  }) {
    if (snapshots.isEmpty) {
      final DateTime now = DateTime.now();
      return SessionSummary(
        sessionId: sessionId,
        startTime: now,
        endTime: now,
        durationSeconds: 0,
        meanFlri: 0,
        medianFlri: 0,
        p95Flri: 0,
        peakFlri: 0,
        minutesLow: 0,
        minutesModerate: 0,
        minutesHigh: 0,
        peakZone: ZoneId.bt,
        totalExposureWeu: 0,
        avgPri: 100,
        alertCount: alertCount,
        totalSteps: 0,
        avgCadenceSpm: 0,
      );
    }

    final List<double> flris =
        snapshots.map((AnalyticsSnapshot s) => s.flri).toList()..sort();
    final double meanFlri =
        flris.reduce((double a, double b) => a + b) / flris.length;
    final double medianFlri = flris[flris.length ~/ 2];
    final double p95Flri =
        flris[((flris.length - 1) * 0.95).round().clamp(0, flris.length - 1)];
    final double peakFlri = flris.last;

    int lowS = 0;
    int modS = 0;
    int highS = 0;
    double priSum = 0;
    double cadenceSum = 0;
    for (final AnalyticsSnapshot s in snapshots) {
      if (s.flri > 65) {
        highS++;
      } else if (s.flri >= 35) {
        modS++;
      } else {
        lowS++;
      }
      priSum += s.pri.reduce((double a, double b) => a + b) / 5.0;
      cadenceSum += s.cadenceSpm;
    }

    final AnalyticsSnapshot last = snapshots.last;
    final double totalPei = last.peiSession.fold(
      0.0,
      (double a, double b) => a + b,
    );

    int peakZoneIdx = 0;
    double peakRho = -1;
    for (final AnalyticsSnapshot s in snapshots) {
      for (int i = 0; i < 5; i++) {
        if (s.zoneRiskRho[i] > peakRho) {
          peakRho = s.zoneRiskRho[i];
          peakZoneIdx = i;
        }
      }
    }

    return SessionSummary(
      sessionId: sessionId,
      startTime: DateTime.fromMillisecondsSinceEpoch(
        snapshots.first.timestampMs,
      ),
      endTime: DateTime.fromMillisecondsSinceEpoch(last.timestampMs),
      durationSeconds: snapshots.length,
      meanFlri: meanFlri,
      medianFlri: medianFlri,
      p95Flri: p95Flri,
      peakFlri: peakFlri,
      minutesLow: lowS / 60.0,
      minutesModerate: modS / 60.0,
      minutesHigh: highS / 60.0,
      peakZone: ZoneId.fromIndex(peakZoneIdx),
      totalExposureWeu: totalPei,
      avgPri: priSum / snapshots.length,
      alertCount: alertCount,
      totalSteps: last.stepCount,
      avgCadenceSpm: cadenceSum / math.max(1, snapshots.length),
      flriDeltaVsPrevious: previousMeanFlri == null
          ? null
          : meanFlri - previousMeanFlri,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final LiveSessionState session = ref.watch(liveSessionProvider);
    final AppSettingsState settings = ref.watch(settingsProvider);
    final List<AnalyticsSnapshot> snaps = session.recentSnapshots;
    final SessionSummary summary = buildSummaryFromSnapshots(
      sessionId: session.activeSessionId ?? 0,
      snapshots: snaps,
      alertCount: session.activeAlerts.length,
    );

    final Map<DateTime, double> dailyPeak = <DateTime, double>{};
    if (snaps.isNotEmpty) {
      final DateTime now = DateTime.now();
      dailyPeak[DateTime(now.year, now.month, now.day)] = summary.peakFlri;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Analysis')),
      body: AnalysisBody(
        snapshots: snaps,
        summary: summary,
        dailyPeakFlri: dailyPeak,
        isLeftFoot: settings.config.isLeftFoot,
      ),
    );
  }
}
