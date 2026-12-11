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
        '${topZone.label} took $shareRounded% of this session\'s weighted exposure.',
      );
    }

    // Recovery during standing
    if (standMinutes >= 5.0 && avgPriStand < 45.0) {
      insights.add(
        'Recovery was lowest during prolonged standing periods (avg PRI ${avgPriStand.round()}); consider brief seated breaks or shifting stance.',
      );
    }

    // High-risk time
    if (summary.minutesHigh > 1.0) {
      insights.add(
        'Foot load spent ${summary.minutesHigh.toStringAsFixed(1)} min in the High band (>65). Consider offloading ${summary.peakZone.label.toLowerCase()} earlier when PTR drops.',
      );
    } else if (summary.minutesModerate > 5.0) {
      insights.add(
        'Load stayed mostly in Low/Moderate bands with ${summary.minutesModerate.toStringAsFixed(1)} min in Moderate.',
      );
    } else {
      insights.add(
        'Overall load remained well within the Low band (mean FLRI ${summary.meanFlri.toStringAsFixed(1)}).',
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
