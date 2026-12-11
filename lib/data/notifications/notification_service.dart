import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../domain/models/alert_event.dart';

class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  int _notifId = 100;

  Future<void> init() async {
    if (_initialized) return;
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    try {
      await _plugin.initialize(initSettings);
      _initialized = true;
    } catch (_) {
      // Safe fallback in headless test environments
    }
  }

  Future<void> showAlert(AlertEvent event) async {
    if (!_initialized) return;
    final (
      String channelId,
      String channelName,
      Importance imp,
    ) = switch (event.severity) {
      AlertSeverity.warning => (
        'insole_warning',
        'High Foot Load Warnings',
        Importance.high,
      ),
      AlertSeverity.advisory => (
        'insole_advisory',
        'Foot Load Advisories',
        Importance.defaultImportance,
      ),
      AlertSeverity.info => (
        'insole_info',
        'Insole Context Notices',
        Importance.low,
      ),
    };

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          channelId,
          channelName,
          importance: imp,
          priority: event.severity == AlertSeverity.warning
              ? Priority.high
              : Priority.defaultPriority,
        );
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();
    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    _notifId++;
    try {
      await _plugin.show(
        _notifId,
        event.title,
        '${event.message} ${event.suggestedAction}',
        details,
      );
    } catch (_) {}
  }
}
