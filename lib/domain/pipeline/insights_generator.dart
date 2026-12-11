import '../models/session_summary.dart';
import '../models/zone.dart';

/// Rule-based plain-language insights generator for the Analysis screen.
class InsightsGenerator {
  InsightsGenerator._();

  static List<String> generate({
    required SessionSummary summary,
    required List<double> peiSharePct,
    required double standMinutes,
    required double avgPriStand,
    required bool warmthNoticed,
    required bool moistureNoticed,
  }) {
    final List<String> insights = <String>[];

    // Dominant exposure zone
    int topZoneIdx = 0;
    for (int i = 1; i < 5; i++) {
      if (peiSharePct[i] > peiSharePct[topZoneIdx]) {
        topZoneIdx = i;
      }
    }
    final ZoneId topZone = ZoneId.fromIndex(topZoneIdx);
    final int shareRounded = peiSharePct[topZoneIdx].round();
    if (shareRounded > 0) {
      insights.add(
        'Most of your foot pressure ($shareRounded%) was carried by your ${topZone.label.toLowerCase()}.',
      );
    }

    // Recovery during standing
    if (standMinutes >= 5.0 && avgPriStand < 45.0) {
      insights.add(
        'Your feet had limited rest during standing (${avgPriStand.round()}% recovery). A brief seated break or shifting weight helps.',
      );
    }

    // High-risk time
    if (summary.minutesHigh > 1.0) {
      insights.add(
        'You spent ${summary.minutesHigh.toStringAsFixed(1)} min in High pressure. Try easing load off your ${summary.peakZone.label.toLowerCase()} earlier.',
      );
    } else if (summary.minutesModerate > 5.0) {
      insights.add(
        'Your pressure stayed mostly comfortable, with ${summary.minutesModerate.toStringAsFixed(1)} min in Moderate load.',
      );
    } else {
      insights.add(
        'Great job — your foot pressure stayed in the comfortable Low zone (avg ${summary.meanFlri.round()}/100).',
      );
    }

    if (warmthNoticed) {
      insights.add(
        'Insole temperature rose ≥2.0 °C above your baseline for at least 60 s; consider checking shoe ventilation.',
      );
    }
    if (moistureNoticed) {
      insights.add(
        'Sustained moisture was detected for >10 min; consider airing out or changing socks.',
      );
    }

    return insights;
  }
}
