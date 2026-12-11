import 'activity_state.dart';

/// Unified sensor packet emitted by all InsoleTransport implementations and CSV replay.
class SensorReading {
  const SensorReading({
    required this.tsMs,
    required this.seq,
    required this.rawFsr,
    required this.tempC,
    required this.wet,
    required this.activity,
  });

  final int tsMs;
  final int seq;
  final List<int> rawFsr;
  final double tempC;
  final int wet;
  final ActivityState activity;

  bool get isValid {
    if (rawFsr.length != 5) return false;
    for (final int v in rawFsr) {
      if (v < 0 || v > 4095) return false;
    }
    if (!tempC.isFinite || tempC < -20.0 || tempC > 80.0) return false;
    if (wet != 0 && wet != 1) return false;
    return true;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SensorReading &&
          tsMs == other.tsMs &&
          seq == other.seq &&
          tempC == other.tempC &&
          wet == other.wet &&
          activity == other.activity &&
          _listEq(rawFsr, other.rawFsr);

  @override
  int get hashCode =>
      Object.hash(tsMs, seq, tempC, wet, activity, Object.hashAll(rawFsr));

  static bool _listEq(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
