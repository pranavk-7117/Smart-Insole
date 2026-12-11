import 'zone.dart';

class SessionSummary {
  const SessionSummary({
    required this.sessionId,
    required this.startTime,
    required this.endTime,
    required this.durationSeconds,
    required this.meanFlri,
    required this.medianFlri,
    required this.p95Flri,
    required this.peakFlri,
    required this.minutesLow,
    required this.minutesModerate,
    required this.minutesHigh,
    required this.peakZone,
    required this.totalExposureWeu,
    required this.avgPri,
    required this.alertCount,
    required this.totalSteps,
    required this.avgCadenceSpm,
    this.flriDeltaVsPrevious,
  });

  final int sessionId;
  final DateTime startTime;
  final DateTime endTime;
  final int durationSeconds;
  final double meanFlri;
  final double medianFlri;
  final double p95Flri;
  final double peakFlri;
  final double minutesLow;
  final double minutesModerate;
  final double minutesHigh;
  final ZoneId peakZone;
  final double totalExposureWeu;
  final double avgPri;
  final int alertCount;
  final int totalSteps;
  final double avgCadenceSpm;
  final double? flriDeltaVsPrevious;
}
