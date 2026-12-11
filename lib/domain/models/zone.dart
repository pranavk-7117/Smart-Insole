import '../../core/constants.dart';

/// The 5 plantar pressure zones in fixed packet order:
/// 0: Big Toe (BT)
/// 1: Medial Forefoot (MF)
/// 2: Lateral Forefoot (LF)
/// 3: Midfoot (MID)
/// 4: Heel (HEEL)
enum ZoneId {
  bt(0, 'BT', 'Big Toe', 1.4),
  mf(1, 'MF', 'Medial Forefoot', 1.4),
  lf(2, 'LF', 'Lateral Forefoot', 1.0),
  mid(3, 'MID', 'Midfoot', 0.6),
  heel(4, 'HEEL', 'Heel', 1.0);

  const ZoneId(this.idx, this.code, this.label, this.defaultWeight);

  final int idx;
  final String code;
  final String label;
  final double defaultWeight;

  (double x, double y) coordinates({required bool isLeftFoot}) {
    final (double rx, double ry) = InsoleConstants.rightFootZoneCoords[idx];
    return isLeftFoot ? (1.0 - rx, ry) : (rx, ry);
  }

  String get suggestedOffloadAction {
    switch (this) {
      case ZoneId.bt:
        return 'Big toe load has stayed high, consider shifting weight toward the heel or resting for a few minutes.';
      case ZoneId.mf:
        return 'Medial forefoot load has stayed high, consider shifting weight outward or taking a short rest.';
      case ZoneId.lf:
        return 'Lateral forefoot load has stayed high, consider balancing stance toward the heel or resting briefly.';
      case ZoneId.mid:
        return 'Midfoot load has stayed elevated, consider offloading by sitting or adjusting footwear support.';
      case ZoneId.heel:
        return 'Heel load has stayed high, consider shifting weight slightly forward or taking a short seated break.';
    }
  }

  static ZoneId fromIndex(int index) => ZoneId.values[index.clamp(0, 4)];
}
