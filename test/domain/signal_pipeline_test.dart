import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_insole/core/constants.dart';
import 'package:smart_insole/domain/models/activity_state.dart';
import 'package:smart_insole/domain/models/analytics_snapshot.dart';
import 'package:smart_insole/domain/models/calibration_profile.dart';
import 'package:smart_insole/domain/models/pipeline_config.dart';
import 'package:smart_insole/domain/models/sensor_reading.dart';
import 'package:smart_insole/domain/models/zone.dart';
import 'package:smart_insole/domain/pipeline/calibration_processor.dart';
import 'package:smart_insole/domain/pipeline/signal_pipeline.dart';

void main() {
  group('SignalPipeline F1-F16', () {
    test('F1 Normalize & F2 Smooth match hand-computed values', () {
      final CalibrationProfile cal = CalibrationProfile(
        zeroOffsets: const <double>[95, 0, 0, 0, 0],
        baselineB: const <double>[0.5, 0.5, 0.5, 0.5, 0.5],
        baselineTempC: 30.0,
        calibrationProgress: 1.0,
        unloadedFlags: const <bool>[false, false, false, false, false],
      );
      final SignalPipeline pipeline = SignalPipeline(calibration: cal);

      // raw[0] = 2095, zero = 95 => p[0] = (2095 - 95)/(4095 - 95) = 2000/4000 = 0.5
      // s[0] = 0.35 * 0.5 + 0.65 * 0.0 = 0.175
      final AnalyticsSnapshot snap = pipeline.processReading(
        const SensorReading(
          tsMs: 1000,
          seq: 1,
          rawFsr: <int>[2095, 0, 0, 0, 0],
          tempC: 30.0,
          wet: 0,
          activity: ActivityState.walk,
        ),
      );

      expect(snap.normalizedP[0], closeTo(0.5, 1e-6));
      expect(snap.smoothedS[0], closeTo(0.175, 1e-6));
      // F3: u[0] = 0.175 / 0.5 = 0.35
      expect(snap.relativeU[0], closeTo(0.35, 1e-6));
    });

    test('F4 Environment modifiers & F5 Exposure rate', () {
      final CalibrationProfile cal = CalibrationProfile(
        zeroOffsets: const <double>[0, 0, 0, 0, 0],
        baselineB: const <double>[0.5, 0.5, 0.5, 0.5, 0.5],
        baselineTempC: 30.0,
        calibrationProgress: 1.0,
        unloadedFlags: const <bool>[false, false, false, false, false],
      );
      final SignalPipeline pipeline = SignalPipeline(calibration: cal);

      // Feed high load on BT during standing (G=1.3, w_BT=1.4)
      // At raw=4095, p=1.0; after several readings s -> 1.0, u = clamp(s/0.5, 0, 2) = 2.0
      late AnalyticsSnapshot snap;
      for (int k = 0; k < 40; k++) {
        snap = pipeline.processReading(
          SensorReading(
            tsMs: 1000 + k * 100,
            seq: k,
            rawFsr: const <int>[4095, 0, 0, 0, 0],
            tempC: 33.0, // deltaT = 3.0 => deltaTf = 1.0
            wet: 1, // m = 1 + 0.25 + 0.35 = 1.60, m_r = 1 + 0.10 + 0.15 = 1.25
            activity: ActivityState.stand,
          ),
        );
      }

      // u[0] = 2.0 -> e[0] = 1.4 * 1.3 * (2.0 - 0.5) = 2.73
      expect(snap.relativeU[0], closeTo(2.0, 1e-3));
      expect(snap.exposureRateE[0], closeTo(2.73, 1e-2));
      expect(snap.exposureRateE[1], closeTo(0.0, 1e-6));
    });

    test('F6 PEI, F7 ARM, F8 Stress Budget & cross-session 8h decay', () {
      final SignalPipeline pipeline = SignalPipeline();

      // 10 seconds of standing load at u = 2.0 on BT (100 samples @ 100ms)
      late AnalyticsSnapshot snap;
      for (int k = 0; k < 100; k++) {
        snap = pipeline.processReading(
          SensorReading(
            tsMs: 1000 + k * 100,
            seq: k,
            rawFsr: const <int>[4095, 0, 0, 0, 0],
            tempC: 30.0,
            wet: 0,
            activity: ActivityState.stand,
          ),
        );
      }

      expect(snap.peiSession[0], greaterThan(0.0));
      expect(snap.pei60[0], closeTo(snap.peiSession[0], 1e-6));
      expect(snap.peiSharePct[0], closeTo(100.0, 1e-6));
      expect(snap.armA[0], inInclusiveRange(0.0, 100.0));
      expect(snap.armA[0], greaterThan(0.0));
      expect(snap.stressBudgetPct[0], inInclusiveRange(0.0, 100.0));

      final double armBefore = snap.armA[0];
      pipeline.applyCrossSessionDecay(const Duration(hours: 8));
      expect(pipeline.currentArm[0], closeTo(armBefore * math.exp(-1.0), 1e-4));
    });

    test('F9 PRI, F10 PTR, F11-F13 FLRI worst-zone-preserving invariant', () {
      final SignalPipeline pipeline = SignalPipeline();
      for (int k = 0; k < 200; k++) {
        final AnalyticsSnapshot snap = pipeline.processReading(
          SensorReading(
            tsMs: 1000 + k * 100,
            seq: k,
            rawFsr: const <int>[3500, 500, 400, 100, 600],
            tempC: 31.0,
            wet: 0,
            activity: ActivityState.walk,
          ),
        );

        final double rhoMax = snap.zoneRiskRho.reduce(math.max);
        expect(snap.flri, greaterThanOrEqualTo(rhoMax - 1e-9));
        expect(snap.flri, lessThanOrEqualTo(100.0));
        expect(snap.worstZone, ZoneId.bt);

        for (int i = 0; i < 5; i++) {
          expect(snap.armA[i], inInclusiveRange(0.0, 100.0));
          expect(snap.stressBudgetPct[i], inInclusiveRange(0.0, 100.0));
          expect(snap.pri[i], inInclusiveRange(0.0, 100.0));
        }
      }
    });

    test('F14 Confidence drops with seq gaps and 5s saturation', () {
      final CalibrationProfile cal = CalibrationProfile(
        zeroOffsets: const <double>[0, 0, 0, 0, 0],
        baselineB: const <double>[0.5, 0.5, 0.5, 0.5, 0.5],
        baselineTempC: 30.0,
        calibrationProgress: 1.0,
        unloadedFlags: const <bool>[false, false, false, false, false],
      );
      final SignalPipeline pipeline = SignalPipeline(calibration: cal);

      // Simulate 5.5 seconds of saturated BT channel (>= 4090) and dropped seqs
      late AnalyticsSnapshot snap;
      for (int k = 0; k < 56; k++) {
        snap = pipeline.processReading(
          SensorReading(
            tsMs: 1000 + k * 100,
            seq: k * 2, // 50% packet loss
            rawFsr: const <int>[4095, 100, 100, 100, 100],
            tempC: 30.0,
            wet: 0,
            activity: ActivityState.stand,
          ),
        );
      }

      expect(snap.saturatedZones[0], isTrue);
      expect(snap.qSig, closeTo(0.9, 1e-6)); // 1 - 0.5 * (1/5) = 0.9
      expect(snap.qLink, lessThan(0.6));
      expect(snap.qCal, closeTo(1.0, 1e-6));
      expect(snap.confidence, lessThan(0.6));
    });

    test('F15 Posture, COP mirroring, and heel-strike step detection', () {
      final CalibrationProfile cal = CalibrationProfile(
        zeroOffsets: const <double>[0, 0, 0, 0, 0],
        baselineB: const <double>[0.5, 0.5, 0.5, 0.5, 0.5],
        baselineTempC: 30.0,
        calibrationProgress: 1.0,
        unloadedFlags: const <bool>[false, false, false, false, false],
      );
      final SignalPipeline rightPipe = SignalPipeline(
        calibration: cal,
        config: const PipelineConfig(isLeftFoot: false),
      );
      final SignalPipeline leftPipe = SignalPipeline(
        calibration: cal,
        config: const PipelineConfig(isLeftFoot: true),
      );

      // 3 heel strikes spaced 800 ms apart (beyond 300ms refractory, allowing swing phase decay)
      late AnalyticsSnapshot rSnap;
      late AnalyticsSnapshot lSnap;
      for (int step = 0; step < 3; step++) {
        final int baseMs = 1000 + step * 800;
        for (int j = 0; j < 3; j++) {
          final SensorReading r = SensorReading(
            tsMs: baseMs + j * 100,
            seq: step * 8 + j,
            rawFsr: const <int>[0, 0, 0, 0, 3000],
            tempC: 30.0,
            wet: 0,
            activity: ActivityState.walk,
          );
          rSnap = rightPipe.processReading(r);
          lSnap = leftPipe.processReading(r);
        }
        for (int j = 3; j < 8; j++) {
          final SensorReading r = SensorReading(
            tsMs: baseMs + j * 100,
            seq: step * 8 + j,
            rawFsr: const <int>[2000, 0, 0, 0, 0],
            tempC: 30.0,
            wet: 0,
            activity: ActivityState.walk,
          );
          rSnap = rightPipe.processReading(r);
          lSnap = leftPipe.processReading(r);
        }
      }

      expect(rSnap.stepCount, 3);
      expect(
        rSnap.cadenceSpm,
        closeTo(6.0, 1e-6),
      ); // 3 steps in 30s window = 6 spm
      expect(rSnap.copX + lSnap.copX, closeTo(1.0, 1e-3));
    });

    test('F16 Context flags: warmth >= 2C for 60s and wet > 600s', () {
      final SignalPipeline pipeline = SignalPipeline();
      late AnalyticsSnapshot snap;
      // 65 seconds at +2.5C and wet=1 (step 1s per packet)
      for (int s = 0; s < 65; s++) {
        snap = pipeline.processReading(
          SensorReading(
            tsMs: 1000 + s * 1000,
            seq: s,
            rawFsr: const <int>[100, 100, 100, 100, 100],
            tempC: 32.5,
            wet: 1,
            activity: ActivityState.rest,
          ),
        );
      }
      expect(snap.warmthNotice, isTrue);
      expect(snap.moistureNotice, isFalse);

      // Continue to > 600 s
      for (int s = 65; s < 610; s++) {
        snap = pipeline.processReading(
          SensorReading(
            tsMs: 1000 + s * 1000,
            seq: s,
            rawFsr: const <int>[100, 100, 100, 100, 100],
            tempC: 32.5,
            wet: 1,
            activity: ActivityState.rest,
          ),
        );
      }
      expect(snap.moistureNotice, isTrue);
    });

    test(
      'CalibrationProcessor computes zero, B_i, T0 and flags unloaded zone',
      () {
        final CalibrationProcessor proc = CalibrationProcessor();
        for (int k = 0; k < 10; k++) {
          proc.addZeroSample(
            SensorReading(
              tsMs: k * 100,
              seq: k,
              rawFsr: const <int>[50, 60, 40, 20, 30],
              tempC: 31.0,
              wet: 0,
              activity: ActivityState.rest,
            ),
          );
        }
        final List<double> zeros = proc.computeZeroOffsets();
        expect(zeros, equals(<double>[50, 60, 40, 20, 30]));

        // Walk with MID (index 3) never loaded
        for (int k = 0; k < 20; k++) {
          proc.addWalkSample(
            SensorReading(
              tsMs: 2000 + k * 100,
              seq: 10 + k,
              rawFsr: const <int>[2500, 2200, 1800, 20, 2600],
              tempC: 31.0,
              wet: 0,
              activity: ActivityState.walk,
            ),
            zeros,
          );
        }
        final CalibrationProfile profile = proc.buildProfile(progress: 1.0);
        expect(profile.unloadedFlags[3], isTrue);
        expect(profile.baselineB[3], InsoleConstants.defaultBaselineB);
        expect(
          profile.baselineB[0],
          greaterThanOrEqualTo(InsoleConstants.baselineFloorB),
        );
        expect(profile.baselineTempC, closeTo(31.0, 1e-6));
      },
    );
  });
}
