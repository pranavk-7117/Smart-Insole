import 'dart:collection';
import 'dart:math' as math;

import '../../core/constants.dart';
import '../../core/utils/ring_buffer.dart';
import '../models/activity_state.dart';
import '../models/analytics_snapshot.dart';
import '../models/calibration_profile.dart';
import '../models/pipeline_config.dart';
import '../models/sensor_reading.dart';
import '../models/zone.dart';
import 'step_detector.dart';

/// Pure-Dart implementation of all signal processing and risk formulas (F1–F16).
class SignalPipeline {
  SignalPipeline({
    CalibrationProfile? calibration,
    PipelineConfig? config,
    List<double>? initialArm,
  }) : _calibration = calibration ?? CalibrationProfile.uncalibrated(),
       _config = config ?? const PipelineConfig(),
       _armA = initialArm != null && initialArm.length == 5
           ? List<double>.from(initialArm)
           : List<double>.filled(5, 0.0) {
    _adaptiveB = List<double>.from(_calibration.baselineB);
  }

  CalibrationProfile _calibration;
  PipelineConfig _config;
  late List<double> _adaptiveB;

  // Per-zone state
  final List<double> _smoothedS = List<double>.filled(5, 0.0);
  final List<double> _sustainedUBar = List<double>.filled(5, 0.0);
  final List<double> _peiSession = List<double>.filled(5, 0.0);
  final List<double> _armA;
  final List<double> _emaRateR = List<double>.filled(5, 0.0);
  final List<double> _emaArmDot = List<double>.filled(5, 0.0);
  final List<double> _continuousLoadRunS = List<double>.filled(5, 0.0);

  // Rolling 60-min PEI60: 3600 bins of 1-second exposure integral + O(1) running sum
  final List<RingBuffer<double>> _pei1sBins = List<RingBuffer<double>>.generate(
    5,
    (_) => RingBuffer<double>(InsoleConstants.oneSecondBinWindowSeconds),
  );
  final List<double> _pei60RunningSum = List<double>.filled(5, 0.0);
  final List<double> _currentBinIntegral = List<double>.filled(5, 0.0);
  double _currentBinElapsedS = 0.0;

  // Rolling 600s PRI recovery window (1 Hz samples of u_i < theta_r)
  final List<Queue<bool>> _recoveryWindow600s = List<Queue<bool>>.generate(
    5,
    (_) => Queue<bool>(),
  );
  final List<int> _recoveryCount600s = List<int>.filled(5, 0);
  double _priAccumulatorS = 0.0;

  // Saturation tracking (channels >= 4090 for > 5 s)
  final List<double> _saturationDurationS = List<double>.filled(5, 0.0);

  // Link quality tracking over last 5 s
  final Queue<(int tsMs, int seq)> _recentSeqs = Queue<(int, int)>();
  int? _lastSeq;
  int _lastTsMs = 0;

  // Context flags (F16)
  double _warmthDurationS = 0.0;
  double _moistureDurationS = 0.0;

  // Raw 10 Hz ring buffer (last 10 min)
  final RingBuffer<SensorReading> rawBuffer = RingBuffer<SensorReading>(
    InsoleConstants.rawRingBufferCapacity,
  );

  final StepDetector _stepDetector = StepDetector();

  CalibrationProfile get calibration => _calibration;
  PipelineConfig get config => _config;
  List<double> get currentArm => List<double>.unmodifiable(_armA);

  void updateCalibration(CalibrationProfile profile) {
    _calibration = profile;
    _adaptiveB = List<double>.from(profile.baselineB);
  }

  void updateConfig(PipelineConfig config) {
    _config = config;
  }

  /// F7 cross-session restart decay: A_i <- A_i * exp(-gap / 8h).
  void applyCrossSessionDecay(Duration gap) {
    if (gap.isNegative || gap.inSeconds == 0) return;
    final double factor = math.exp(
      -gap.inSeconds / InsoleConstants.armCrossSessionTauSeconds,
    );
    for (int i = 0; i < 5; i++) {
      _armA[i] = (_armA[i] * factor).clamp(0.0, 100.0);
    }
  }

  /// Processes one [SensorReading] (nominally ~10 Hz) and returns the updated
  /// [AnalyticsSnapshot].
  AnalyticsSnapshot processReading(SensorReading reading) {
    rawBuffer.add(reading);

    final double dt;
    if (_lastTsMs == 0 || reading.tsMs <= _lastTsMs) {
      dt = InsoleConstants.nominalDtSeconds;
    } else {
      dt = ((reading.tsMs - _lastTsMs) / 1000.0).clamp(0.01, 2.0);
    }
    _lastTsMs = reading.tsMs;

    // Track link quality (5s window)
    _recentSeqs.addLast((reading.tsMs, reading.seq));
    final int linkCutoff =
        reading.tsMs -
        (InsoleConstants.linkConfidenceWindowSeconds * 1000).round();
    while (_recentSeqs.isNotEmpty && _recentSeqs.first.$1 < linkCutoff) {
      _recentSeqs.removeFirst();
    }
    _lastSeq = reading.seq;

    // F4: Thermal & Moisture modifiers
    final double deltaT = reading.tempC - _calibration.baselineTempC;
    final double deltaTf = (deltaT / InsoleConstants.thermalDenominatorC).clamp(
      0.0,
      1.0,
    );
    final double wf = reading.wet == 1 ? 1.0 : 0.0;
    final double m = 1.0 + 0.25 * wf + 0.35 * deltaTf;
    final double mr = 1.0 + 0.10 * wf + 0.15 * deltaTf;

    // F16: Context flags
    if (deltaT >= InsoleConstants.warmthDeltaThresholdC) {
      _warmthDurationS += dt;
    } else {
      _warmthDurationS = 0.0;
    }
    if (reading.wet == 1) {
      _moistureDurationS += dt;
    } else {
      _moistureDurationS = 0.0;
    }

    final int rawSum =
        reading.rawFsr.fold(0, (int a, int b) => a + b);
    final int maxRaw = reading.rawFsr.reduce(math.max);
    // Posture classification robust to partial sensor coverage:
    // - Sitting: low total load AND no zone above seated peak (< 3680)
    // - Standing: significant total load (>= 7200) with at least one weight-bearing zone (>= 3700)
    final ActivityState effectiveActivity;
    if (reading.activity == ActivityState.walk) {
      effectiveActivity = ActivityState.walk;
    } else if (rawSum < 10300 && maxRaw < 3680) {
      effectiveActivity = ActivityState.rest;
    } else if (rawSum >= 7200 && maxRaw >= 3700) {
      effectiveActivity = ActivityState.stand;
    } else {
      effectiveActivity = reading.activity;
    }
    final double g = effectiveActivity.gainG;

    final List<double> pList = List<double>.filled(5, 0.0);
    final List<double> sList = List<double>.filled(5, 0.0);
    final List<double> uList = List<double>.filled(5, 0.0);
    final List<double> uBarList = List<double>.filled(5, 0.0);
    final List<double> eList = List<double>.filled(5, 0.0);
    final List<double> pei60List = List<double>.filled(5, 0.0);
    final List<double> capList = List<double>.filled(5, 0.0);
    final List<double> budgetList = List<double>.filled(5, 0.0);
    final List<double> sbPctList = List<double>.filled(5, 0.0);
    final List<double> priList = List<double>.filled(5, 0.0);
    final List<double> ptrList = List<double>.filled(5, 0.0);
    final List<double> lList = List<double>.filled(5, 0.0);
    final List<double> rhoList = List<double>.filled(5, 0.0);
    final List<bool> satZones = List<bool>.filled(5, false);

    final double emaUAlpha = 1.0 - math.exp(-dt / _config.uBarTauSeconds);
    final double emaPtrAlpha =
        1.0 - math.exp(-dt / InsoleConstants.ptrEmaTauSeconds);

    _currentBinElapsedS += dt;
    final bool flush1sBin = _currentBinElapsedS >= 1.0;

    _priAccumulatorS += dt;
    final bool recordPriSample = _priAccumulatorS >= 1.0;

    for (int i = 0; i < 5; i++) {
      // Saturation tracking (F14)
      if (reading.rawFsr[i] >= InsoleConstants.saturationAdcThreshold) {
        _saturationDurationS[i] += dt;
      } else {
        _saturationDurationS[i] = 0.0;
      }
      satZones[i] =
          _saturationDurationS[i] > InsoleConstants.saturationWindowSeconds;

      // F1: Normalize
      final double z = _calibration.zeroOffsets[i];
      final double denom = math.max(1.0, InsoleConstants.adcMax - z);
      final double p = ((reading.rawFsr[i] - z) / denom).clamp(0.0, 1.0);
      pList[i] = p;

      // F2: Smooth
      final double s =
          _config.alphaS * p + (1.0 - _config.alphaS) * _smoothedS[i];
      _smoothedS[i] = s;
      sList[i] = s;

      // F3: Adaptive baseline-relative load & sustained load
      final double b = math.max(
        InsoleConstants.baselineFloorB,
        _adaptiveB[i],
      );
      final double u = (s / b).clamp(0.0, 2.0);
      uList[i] = u;
      _sustainedUBar[i] = emaUAlpha * u + (1.0 - emaUAlpha) * _sustainedUBar[i];
      uBarList[i] = _sustainedUBar[i];

      // Continuously learn normal standing/walking baseline per zone (tau = 45s)
      // while pausing learning during acute overload or true saturation.
      if (effectiveActivity != ActivityState.rest &&
          s > 0.15 &&
          s < 0.988 &&
          u <= 1.12) {
        final double learnAlpha = 1.0 - math.exp(-dt / 45.0);
        _adaptiveB[i] =
            (_adaptiveB[i] + learnAlpha * (s - _adaptiveB[i])).clamp(0.25, 0.985);
      }

      // F5: Exposure rate
      final double w = _config.zoneWeights[i];
      final double e = w * g * math.max(0.0, u - _config.theta);
      eList[i] = e;

      // F6: PEI session & 60-min rolling PEI60
      final double dPei = (1.0 / 60.0) * e * dt;
      _peiSession[i] += dPei;
      _currentBinIntegral[i] += dPei;

      if (flush1sBin) {
        if (_pei1sBins[i].isFull) {
          final double? oldest = _pei1sBins[i].oldest;
          if (oldest != null) {
            _pei60RunningSum[i] =
                math.max(0.0, _pei60RunningSum[i] - oldest);
          }
        }
        _pei1sBins[i].add(_currentBinIntegral[i]);
        _pei60RunningSum[i] += _currentBinIntegral[i];
        _currentBinIntegral[i] = 0.0;
      }

      pei60List[i] = _pei60RunningSum[i] + _currentBinIntegral[i];

      // F7: ARM (0-100)
      if (e > 0.0) {
        _armA[i] = (_armA[i] + _config.kA * e * m * dt).clamp(0.0, 100.0);
      } else {
        final double tau = u < _config.thetaR
            ? _config.tauRecSeconds
            : _config.tauSlowSeconds;
        _armA[i] = (_armA[i] * math.exp(-dt / tau)).clamp(0.0, 100.0);
      }

      // F8: Stress budget
      final double cap = _config.e0 * (1.0 - _config.kappa * _armA[i] / 100.0);
      capList[i] = cap;
      final double budget = cap - pei60List[i];
      budgetList[i] = budget;
      final double sbPct = cap <= 0.0
          ? 0.0
          : 100.0 * (budget / cap).clamp(0.0, 1.0);
      sbPctList[i] = sbPct;

      // F9: PRI (0-100)
      final bool isRecovering = u < _config.thetaR;
      if (isRecovering) {
        _continuousLoadRunS[i] = 0.0;
      } else {
        _continuousLoadRunS[i] += dt;
      }
      if (recordPriSample) {
        _recoveryWindow600s[i].addLast(isRecovering);
        if (isRecovering) _recoveryCount600s[i]++;
        if (_recoveryWindow600s[i].length > InsoleConstants.priWindowSeconds) {
          final bool removed = _recoveryWindow600s[i].removeFirst();
          if (removed) _recoveryCount600s[i]--;
        }
      }
      final double rFrac = _recoveryWindow600s[i].isEmpty
          ? (isRecovering ? 1.0 : 0.0)
          : _recoveryCount600s[i] / _recoveryWindow600s[i].length;
      final double c1 = math.min(1.0, rFrac / _config.rTarget);
      final double c2 =
          1.0 - math.min(1.0, _continuousLoadRunS[i] / _config.tMaxSeconds);
      priList[i] = (100.0 * (0.6 * c1 + 0.4 * c2)).clamp(0.0, 100.0);

      // F10: PTR (minutes)
      _emaRateR[i] = emaPtrAlpha * e + (1.0 - emaPtrAlpha) * _emaRateR[i];
      final double instantArmDot = _config.kA * e * m * 60.0;
      _emaArmDot[i] =
          emaPtrAlpha * instantArmDot + (1.0 - emaPtrAlpha) * _emaArmDot[i];
      final double drain =
          _emaRateR[i] + _config.e0 * (_config.kappa / 100.0) * _emaArmDot[i];
      if (budget <= 0.0) {
        ptrList[i] = 0.0;
      } else if (drain < InsoleConstants.ptrMinDrainThreshold) {
        ptrList[i] = double.infinity;
      } else {
        ptrList[i] = budget / drain;
      }

      // F11: Sustained load term L_i
      lList[i] = (uBarList[i] * g * w / 1.4).clamp(0.0, 1.0);

      // F12: Zone risk score rho_i
      // Balanced composite so Sitting (<7500 sum) = Low (~15-28),
      // Normal Standing = Moderate (~42-55), Hard/Excess Pressure = High (70+).
      final double baseRho = mr *
          100.0 *
          (0.26 * lList[i] +
              0.22 * (_armA[i] / 100.0) +
              0.18 * (1.0 - sbPct / 100.0) +
              0.14 * (1.0 - priList[i] / 100.0));

      // Acute overload boost:
      // - Relative to learned baseline: react to either instantaneous or sustained overload (> 1.045)
      //   so hard presses on near-ceiling 1 kOhm sensors (u = 1.06-1.09) reach High without 20s lag.
      // - Single-zone focal/finger press (rawSum < 7000): smooth ramp from s = 0.925 (~3788)
      //   to s = 0.970 (~3972) so hard finger presses reach High (65+) across all zones.
      // - Multi-zone standing/foot placement (rawSum >= 7000): triggers at true saturation s >= 0.994 (~4070+).
      final double peakU = math.max(u, uBarList[i]);
      final double excessU = math.max(0.0, peakU - 1.045);
      final double uBoost = (excessU / 0.055).clamp(0.0, 1.0) * 55.0;
      final double peakSat;
      if (rawSum < 7000) {
        peakSat = ((s - 0.925) / 0.045).clamp(0.0, 1.0) * 65.0;
      } else {
        peakSat = s >= 0.994
            ? 54.0 + ((s - 0.994) / 0.006).clamp(0.0, 1.0) * 26.0
            : 0.0;
      }

      double rawRho = baseRho + math.max(uBoost, peakSat);

      // When foot/zone is genuinely offloaded (s < contactThreshold), acute risk
      // drops into Low so removing your foot doesn't stay stuck at Moderate.
      if (s < _config.contactC) {
        rawRho = math.min(rawRho * 0.25, 18.0);
      } else if (u < _config.theta && peakSat <= 0.0) {
        // Soft press below exposure threshold stays in Low (< 35)
        rawRho = math.min(rawRho, 30.0);
      }

      rhoList[i] = rawRho.clamp(0.0, 100.0);
    }

    if (flush1sBin) {
      _currentBinElapsedS = 0.0;
    }
    if (recordPriSample) {
      _priAccumulatorS = 0.0;
    }

    // F6: PEI share %
    final double totalPei = _peiSession.fold(
      0.0,
      (double a, double b) => a + b,
    );
    final List<double> peiSharePct = List<double>.generate(5, (int i) {
      if (totalPei <= 1e-9) return 0.0;
      return (_peiSession[i] / totalPei) * 100.0;
    });

    // F10: Overall PTR = min_i PTR_i
    double minPtr = double.infinity;
    for (final double p in ptrList) {
      if (p < minPtr) minPtr = p;
    }

    // F13: FLRI (worst-zone-preserving)
    int worstIdx = 0;
    double rhoMax = rhoList[0];
    for (int i = 1; i < 5; i++) {
      if (rhoList[i] > rhoMax) {
        rhoMax = rhoList[i];
        worstIdx = i;
      }
    }
    double othersSum = 0.0;
    for (int i = 0; i < 5; i++) {
      if (i != worstIdx) othersSum += rhoList[i];
    }
    final double othersMean = othersSum / 4.0;
    final double flri = (rhoMax + (100.0 - rhoMax) * 0.3 * (othersMean / 100.0))
        .clamp(0.0, 100.0);

    // F14: Confidence
    final double qLink = _computeQLink();
    final double qCal = 0.6 + 0.4 * _calibration.calibrationProgress;
    final int saturatedCount = satZones.where((bool b) => b).length;
    final double qSig = 1.0 - 0.5 * (saturatedCount / 5.0);
    final double conf = (qLink * qCal * qSig).clamp(0.0, 1.0);

    // F15: Posture / gait analytics
    final double sumS = sList.fold(0.0, (double a, double b) => a + b);
    final List<double> loadDist = List<double>.generate(5, (int i) {
      if (sumS <= 1e-6) return 0.0;
      return (sList[i] / sumS) * 100.0;
    });

    final double forefoot = sList[0] + sList[1] + sList[2];
    final double rearfoot = sList[3] + sList[4];
    final double forefootRearfoot = sumS <= 1e-6
        ? 0.0
        : forefoot / math.max(1e-4, rearfoot);

    final double medial = sList[0] + sList[1];
    final double lateral = sList[2];
    final double medialLateral = sumS <= 1e-6
        ? 0.0
        : medial / math.max(1e-4, lateral);

    double copX = _config.isLeftFoot ? 0.52 : 0.48;
    double copY = 0.50;
    if (sumS > 1e-6) {
      double wx = 0.0;
      double wy = 0.0;
      for (int i = 0; i < 5; i++) {
        final (double zx, double zy) = ZoneId.fromIndex(
          i,
        ).coordinates(isLeftFoot: _config.isLeftFoot);
        wx += sList[i] * zx;
        wy += sList[i] * zy;
      }
      copX = (wx / sumS).clamp(0.0, 1.0);
      copY = (wy / sumS).clamp(0.0, 1.0);
    }

    _stepDetector.update(
      timestampMs: reading.tsMs,
      sHeel: sList[ZoneId.heel.idx],
      bHeel: math.max(
        InsoleConstants.baselineFloorB,
        _calibration.baselineB[ZoneId.heel.idx],
      ),
    );

    return AnalyticsSnapshot(
      timestampMs: reading.tsMs,
      rawFsr: List<int>.unmodifiable(reading.rawFsr),
      normalizedP: List<double>.unmodifiable(pList),
      smoothedS: List<double>.unmodifiable(sList),
      relativeU: List<double>.unmodifiable(uList),
      sustainedUBar: List<double>.unmodifiable(uBarList),
      exposureRateE: List<double>.unmodifiable(eList),
      peiSession: List<double>.unmodifiable(_peiSession),
      pei60: List<double>.unmodifiable(pei60List),
      peiSharePct: List<double>.unmodifiable(peiSharePct),
      armA: List<double>.unmodifiable(_armA),
      cap: List<double>.unmodifiable(capList),
      budget: List<double>.unmodifiable(budgetList),
      stressBudgetPct: List<double>.unmodifiable(sbPctList),
      pri: List<double>.unmodifiable(priList),
      ptrMinutes: List<double>.unmodifiable(ptrList),
      minPtrMinutes: minPtr,
      sustainedLoadL: List<double>.unmodifiable(lList),
      zoneRiskRho: List<double>.unmodifiable(rhoList),
      flri: flri,
      worstZone: ZoneId.fromIndex(worstIdx),
      confidence: conf,
      qLink: qLink,
      qCal: qCal,
      qSig: qSig,
      loadDistributionPct: List<double>.unmodifiable(loadDist),
      forefootRearfootRatio: forefootRearfoot,
      medialLateralRatio: medialLateral,
      copX: copX,
      copY: copY,
      stepCount: _stepDetector.totalSteps,
      cadenceSpm: _stepDetector.cadenceSpm(),
      tempC: reading.tempC,
      deltaT: deltaT,
      wet: reading.wet,
      activity: effectiveActivity,
      warmthNotice: _warmthDurationS >= InsoleConstants.warmthSustainedSeconds,
      moistureNotice:
          _moistureDurationS > InsoleConstants.moistureSustainedSeconds,
      saturatedZones: List<bool>.unmodifiable(satZones),
    );
  }

  double _computeQLink() {
    if (_recentSeqs.length < 2) return 1.0;
    final int firstSeq = _recentSeqs.first.$2;
    final int lastSeq = _lastSeq ?? firstSeq;
    final int expected = ((lastSeq - firstSeq) & 0xFFFF) + 1;
    if (expected <= 0) return 1.0;
    return (_recentSeqs.length / expected).clamp(0.0, 1.0);
  }

  void resetSession() {
    for (int i = 0; i < 5; i++) {
      _smoothedS[i] = 0.0;
      _sustainedUBar[i] = 0.0;
      _peiSession[i] = 0.0;
      _emaRateR[i] = 0.0;
      _emaArmDot[i] = 0.0;
      _continuousLoadRunS[i] = 0.0;
      _currentBinIntegral[i] = 0.0;
      _pei60RunningSum[i] = 0.0;
      _pei1sBins[i].clear();
      _recoveryWindow600s[i].clear();
      _recoveryCount600s[i] = 0;
      _saturationDurationS[i] = 0.0;
    }
    _currentBinElapsedS = 0.0;
    _priAccumulatorS = 0.0;
    _recentSeqs.clear();
    _lastSeq = null;
    _lastTsMs = 0;
    _warmthDurationS = 0.0;
    _moistureDurationS = 0.0;
    rawBuffer.clear();
    _stepDetector.reset();
  }
}
