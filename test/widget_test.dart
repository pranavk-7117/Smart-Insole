import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_insole/core/providers/app_providers.dart';
import 'package:smart_insole/core/theme/app_theme.dart';
import 'package:smart_insole/data/notifications/notification_service.dart';
import 'package:smart_insole/features/alerts/alerts_screen.dart';
import 'package:smart_insole/features/live/live_dashboard_screen.dart';

void main() {
  testWidgets('LiveDashboardScreen shows disconnected empty state', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationServiceProvider.overrideWithValue(NotificationService()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const LiveDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No Smart Insole Connected'), findsOneWidget);
    expect(find.text('Connect to ESP32 Insole'), findsOneWidget);
  });

  testWidgets('AlertsScreen renders empty state and filter chips', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationServiceProvider.overrideWithValue(NotificationService()),
        ],
        child: MaterialApp(theme: AppTheme.light(), home: const AlertsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alerts'), findsOneWidget);
    expect(find.text('All Severities'), findsOneWidget);
    expect(find.text('All Zones'), findsOneWidget);
    expect(find.text('No alerts recorded'), findsOneWidget);
  });
}
