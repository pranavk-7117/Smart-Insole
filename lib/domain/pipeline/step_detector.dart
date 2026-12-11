import 'dart:collection';
import '../../core/constants.dart';

/// Detects heel-strike steps and computes 30-second rolling cadence (F15).
class StepDetector {
  StepDetector();

  final Queue<int> _stepTimestampsMs = Queue<int>();
  bool _wasAboveThreshold = false;
  int? _lastStepMs;
  int _totalSteps = 0;

  int get totalSteps => _totalSteps;

  /// Updates detector with smoothed heel pressure [sHeel] and heel baseline [bHeel].
  /// Returns true if a new step was detected at [timestampMs].
  bool update({
    required int timestampMs,
    required double sHeel,
    required double bHeel,
  }) {
    final double threshold = InsoleConstants.heelStrikeFraction * bHeel;
    final bool isAbove = sHeel >= threshold;
    bool stepDetected = false;

    if (isAbove && !_wasAboveThreshold) {
      final int? last = _lastStepMs;
      if (last == null ||
          (timestampMs - last) >= InsoleConstants.stepRefractoryMs) {
        _totalSteps++;
        _lastStepMs = timestampMs;
        _stepTimestampsMs.addLast(timestampMs);
        stepDetected = true;
      }
    }
    _wasAboveThreshold = isAbove;

    // Prune steps older than 30 s
    final int cutoff =
        timestampMs - (InsoleConstants.cadenceWindowSeconds * 1000);
    while (_stepTimestampsMs.isNotEmpty && _stepTimestampsMs.first < cutoff) {
      _stepTimestampsMs.removeFirst();
    }

    return stepDetected;
  }

  /// Cadence in steps/min over the last 30 s.
  double cadenceSpm() {
    if (_stepTimestampsMs.isEmpty) return 0.0;
    return _stepTimestampsMs.length *
        (60.0 / InsoleConstants.cadenceWindowSeconds);
  }

  void reset() {
    _stepTimestampsMs.clear();
    _wasAboveThreshold = false;
    _lastStepMs = null;
    _totalSteps = 0;
  }
}
