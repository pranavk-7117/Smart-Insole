import 'activity_state.dart';
import 'zone.dart';

enum AlertSeverity {
  info(0, 'Info'),
  advisory(1, 'Advisory'),
  warning(2, 'Warning');

  const AlertSeverity(this.level, this.label);
  final int level;
  final String label;

  static AlertSeverity fromLevel(int level) {
    if (level >= 2) return AlertSeverity.warning;
    if (level == 1) return AlertSeverity.advisory;
    return AlertSeverity.info;
  }
}

enum AlertType {
  zoneLoad,
  flri,
  ptr,
  lowConfidence,
  warmth,
  moisture,
  linkLost,
  calibrationMissing,
  sensorSaturation,
}

class AlertEvent {
  const AlertEvent({
    required this.id,
    required this.timestamp,
    required this.severity,
    required this.type,
    this.zone,
    required this.title,
    required this.message,
    required this.suggestedAction,
    required this.flri,
    required this.ptrMinutes,
    required this.activity,
    this.acknowledged = false,
  });

  final String id;
  final DateTime timestamp;
  final AlertSeverity severity;
  final AlertType type;
  final ZoneId? zone;
  final String title;
  final String message;
  final String suggestedAction;
  final double flri;
  final double ptrMinutes;
  final ActivityState activity;
  final bool acknowledged;

  AlertEvent copyWith({bool? acknowledged}) {
    return AlertEvent(
      id: id,
      timestamp: timestamp,
      severity: severity,
      type: type,
      zone: zone,
      title: title,
      message: message,
      suggestedAction: suggestedAction,
      flri: flri,
      ptrMinutes: ptrMinutes,
      activity: activity,
      acknowledged: acknowledged ?? this.acknowledged,
    );
  }
}
