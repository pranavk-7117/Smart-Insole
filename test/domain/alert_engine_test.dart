import 'package:flutter_test/flutter_test.dart';
import 'package:smart_insole/domain/alerts/alert_engine.dart';
import 'package:smart_insole/domain/models/activity_state.dart';
import 'package:smart_insole/domain/models/alert_event.dart';
import 'package:smart_insole/domain/models/analytics_snapshot.dart';
import 'package:smart_insole/domain/models/zone.dart';

AnalyticsSnapshot _makeSnapshot({
  required double flri,
  required List<double> rho,
  double minPtr = 120.0,
  double confidence = 1.0,
}) {
  return AnalyticsSnapshot(
    timestampMs: 1000,
    rawFsr: const <int>[0, 0, 0, 0, 0],
    normalizedP: const <double>[0, 0, 0, 0, 0],
    smoothedS: const <double>[0, 0, 0, 0, 0],
    relativeU: const <double>[0, 0, 0, 0, 0],
    sustainedUBar: const <double>[0, 0, 0, 0, 0],
    exposureRateE: const <double>[0, 0, 0, 0, 0],
    peiSession: const <double>[0, 0, 0, 0, 0],
    pei60: const <double>[0, 0, 0, 0, 0],
    peiSharePct: const <double>[0, 0, 0, 0, 0],
    armA: const <double>[0, 0, 0, 0, 0],
    cap: const <double>[30, 30, 30, 30, 30],
    budget: const <double>[30, 30, 30, 30, 30],
    stressBudgetPct: const <double>[100, 100, 100, 100, 100],
    pri: const <double>[100, 100, 100, 100, 100],
    ptrMinutes: List<double>.filled(5, minPtr),
    minPtrMinutes: minPtr,
    sustainedLoadL: const <double>[0, 0, 0, 0, 0],
    zoneRiskRho: rho,
    flri: flri,
    worstZone: ZoneId.bt,
    confidence: confidence,
    qLink: 1.0,
    qCal: 1.0,
    qSig: 1.0,
    loadDistributionPct: const <double>[20, 20, 20, 20, 20],
    forefootRearfootRatio: 1.0,
    medialLateralRatio: 1.0,
    copX: 0.5,
    copY: 0.5,
    stepCount: 0,
    cadenceSpm: 0.0,
    tempC: 30.0,
    deltaT: 0.0,
    wet: 0,
    activity: ActivityState.stand,
    warmthNotice: false,
    moistureNotice: false,
    saturatedZones: const <bool>[false, false, false, false, false],
  );
}

void main() {
  group('AlertEngine hysteresis & gating', () {
    test('Escalates on exactly N=3 qualifying ticks and steps down on M=5', () {
      final AlertEngine engine = AlertEngine();
      final DateTime t0 = DateTime(2026, 11, 28, 12, 0, 0);

      final AnalyticsSnapshot warnSnap = _makeSnapshot(
        flri: 72.0,
        rho: const <double>[70, 10, 10, 10, 10],
        minPtr: 8.0,
      );

      // Tick 1 & 2: must remain level 0
      AlertTickResult r1 = engine.evaluateTick(
        warnSnap,
        now: t0,
        isCalibrated: true,
      );
      expect(r1.globalLevel, 0);
      expect(r1.events, isEmpty);

      AlertTickResult r2 = engine.evaluateTick(
        warnSnap,
        now: t0.add(const Duration(seconds: 1)),
        isCalibrated: true,
      );
      expect(r2.globalLevel, 0);

      // Tick 3 (N=3): escalates to level 2 and triggers haptic
      AlertTickResult r3 = engine.evaluateTick(
        warnSnap,
        now: t0.add(const Duration(seconds: 2)),
        isCalibrated: true,
      );
      expect(r3.globalLevel, 2);
      expect(r3.shouldTriggerHaptic, isTrue);
      expect(
        r3.events.any((AlertEvent e) => e.severity == AlertSeverity.warning),
        isTrue,
      );

      // Now feed Normal ticks: requires M=5 ticks to step down 2 -> 1
      final AnalyticsSnapshot normalSnap = _makeSnapshot(
        flri: 10.0,
        rho: const <double>[10, 5, 5, 5, 5],
        minPtr: 120.0,
      );
      for (int i = 0; i < 4; i++) {
        final AlertTickResult res = engine.evaluateTick(
          normalSnap,
          now: t0.add(Duration(seconds: 3 + i)),
          isCalibrated: true,
        );
        expect(res.globalLevel, 2);
      }
      final AlertTickResult stepDown1 = engine.evaluateTick(
        normalSnap,
        now: t0.add(const Duration(seconds: 7)),
        isCalibrated: true,
      );
      expect(stepDown1.globalLevel, 1);

      // 5 more Normal ticks to step down 1 -> 0
      for (int i = 0; i < 4; i++) {
        final AlertTickResult res = engine.evaluateTick(
          normalSnap,
          now: t0.add(Duration(seconds: 8 + i)),
          isCalibrated: true,
        );
        expect(res.globalLevel, 1);
      }
      final AlertTickResult stepDown0 = engine.evaluateTick(
        normalSnap,
        now: t0.add(const Duration(seconds: 12)),
        isCalibrated: true,
      );
      expect(stepDown0.globalLevel, 0);
    });

    test(
      'Blocks escalation when confidence < 0.6 and emits low-signal alert',
      () {
        final AlertEngine engine = AlertEngine();
        final DateTime t0 = DateTime(2026, 11, 28, 12, 0, 0);
        final AnalyticsSnapshot lowConfWarn = _makeSnapshot(
          flri: 80.0,
          rho: const <double>[80, 10, 10, 10, 10],
          confidence: 0.45,
        );

        late AlertTickResult last;
        for (int i = 0; i < 4; i++) {
          last = engine.evaluateTick(
            lowConfWarn,
            now: t0.add(Duration(seconds: i)),
            isCalibrated: true,
          );
        }
        expect(last.globalLevel, 0);
        expect(last.shouldTriggerHaptic, isFalse);
      },
    );
  });
}
