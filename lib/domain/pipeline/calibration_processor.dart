import 'dart:math' as math;

import '../../core/constants.dart';
import '../models/calibration_profile.dart';
import '../models/sensor_reading.dart';

/// Pure-Dart processor for the 3-step Calibration Wizard (Section 6).
class CalibrationProcessor {
  CalibrationProcessor({this.isLeftFoot = false});

  final bool isLeftFoot;

  final List<List<int>> _zeroSamples = List<List<int>>.generate(
    5,
    (_) => <int>[],
  );
  final List<List<double>> _standSamples = List<List<double>>.generate(
    5,
    (_) => <double>[],
  );
  final List<List<double>> _walkSamples = List<List<double>>.generate(
    5,
    (_) => <double>[],
  );
  final List<double> _tempSamples = <double>[];

  final List<double> _smoothed = List<double>.filled(5, 0.0);

  void addZeroSample(SensorReading reading) {
    for (int i = 0; i < 5; i++) {
      _zeroSamples[i].add(reading.rawFsr[i]);
    }
    _tempSamples.add(reading.tempC);
  }

  List<double> computeZeroOffsets() {
    return List<double>.generate(5, (int i) {
      if (_zeroSamples[i].isEmpty) return 0.0;
      final List<int> quiet =
          _zeroSamples[i].where((int e) => e <= 600).toList();
      final List<double> vals =
          (quiet.isNotEmpty ? quiet : _zeroSamples[i])
              .map((int e) => e.toDouble())
              .toList()
            ..sort();
      return _median(vals).clamp(0.0, 400.0);
    });
  }

  void addStandSample(SensorReading reading, List<double> zeroOffsets) {
    _updateSmoothed(reading, zeroOffsets);
    for (int i = 0; i < 5; i++) {
      _standSamples[i].add(_smoothed[i]);
    }
    _tempSamples.add(reading.tempC);
  }

  List<double> computeStandingProfile() {
    return List<double>.generate(5, (int i) {
      if (_standSamples[i].isEmpty) return 0.0;
      // Skip initial 1.5s settling samples when enough data is collected.
      final int skip = _standSamples[i].length > 25 ? 15 : 0;
      final List<double> settled = _standSamples[i].sublist(skip);
      final List<double> loaded =
          settled
              .where((double s) => s > InsoleConstants.contactThreshold)
              .toList()
            ..sort();
      if (loaded.isEmpty) return 0.0;
      return _percentile(loaded, 0.60);
    });
  }

  void addWalkSample(SensorReading reading, List<double> zeroOffsets) {
    _updateSmoothed(reading, zeroOffsets);
    for (int i = 0; i < 5; i++) {
      _walkSamples[i].add(_smoothed[i]);
    }
    _tempSamples.add(reading.tempC);
  }

  /// Returns true if zone [i] has received at least one walking sample above [c].
  bool isZoneLoaded(int i) {
    return _walkSamples[i].any(
      (double s) => s > InsoleConstants.contactThreshold,
    );
  }

  CalibrationProfile buildProfile({
    required double progress,
    List<double>? zeroOffsetsOverride,
    List<double>? standingOverride,
  }) {
    final List<double> zeros = zeroOffsetsOverride ?? computeZeroOffsets();
    final List<double> standing = standingOverride ?? computeStandingProfile();
    final List<bool> unloaded = List<bool>.filled(5, false);
    final List<double> baselines = List<double>.generate(5, (int i) {
      final double standVal = i < standing.length ? standing[i] : 0.0;
      final List<double> loaded =
          _walkSamples[i]
              .where((double s) => s > InsoleConstants.contactThreshold)
              .toList()
            ..sort();
      if (loaded.isEmpty) {
        if (standVal > InsoleConstants.contactThreshold) {
          return math.max(InsoleConstants.baselineFloorB, standVal);
        }
        unloaded[i] = true;
        return InsoleConstants.recommendedBaselineB[i];
      }
      final double p90 = _percentile(loaded, 0.90);
      return math.max(
        InsoleConstants.baselineFloorB,
        math.max(p90, standVal),
      );
    });

    final double baseTemp = _tempSamples.isEmpty
        ? InsoleConstants.defaultBaselineTempC
        : _median(List<double>.from(_tempSamples)..sort());

    return CalibrationProfile(
      zeroOffsets: zeros,
      baselineB: baselines,
      baselineTempC: baseTemp,
      calibrationProgress: progress.clamp(0.0, 1.0),
      unloadedFlags: unloaded,
      standingProfile: standing,
      calibratedAt: DateTime.now(),
      isLeftFoot: isLeftFoot,
    );
  }

  void reset() {
    for (int i = 0; i < 5; i++) {
      _zeroSamples[i].clear();
      _standSamples[i].clear();
      _walkSamples[i].clear();
      _smoothed[i] = 0.0;
    }
    _tempSamples.clear();
  }

  void _updateSmoothed(SensorReading reading, List<double> zeros) {
    for (int i = 0; i < 5; i++) {
      final double denom = math.max(1.0, InsoleConstants.adcMax - zeros[i]);
      final double p = ((reading.rawFsr[i] - zeros[i]) / denom).clamp(0.0, 1.0);
      _smoothed[i] =
          InsoleConstants.alphaSmooth * p +
          (1.0 - InsoleConstants.alphaSmooth) * _smoothed[i];
    }
  }

  static double _median(List<double> sorted) {
    if (sorted.isEmpty) return 0.0;
    final int mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[mid];
    return 0.5 * (sorted[mid - 1] + sorted[mid]);
  }

  static double _percentile(List<double> sorted, double q) {
    if (sorted.isEmpty) return 0.0;
    if (sorted.length == 1) return sorted.first;
    final double pos = q * (sorted.length - 1);
    final int lower = pos.floor();
    final int upper = pos.ceil();
    if (lower == upper) return sorted[lower];
    final double frac = pos - lower;
    return sorted[lower] * (1.0 - frac) + sorted[upper] * frac;
  }
}
