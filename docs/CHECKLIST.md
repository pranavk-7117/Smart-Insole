# Adaptive Smart Insole — Master Requirements Checklist

## Milestone 1: Project Skeleton, Theme, Navigation & Constants
- [x] **R-001**: Flutter 3.x project initialized in `e:\Smart Insole` with Android-first & iOS-compatible setup (`pubspec.yaml`).
- [x] **R-002**: Feature-first folder structure (`core/`, `domain/`, `data/transports/`, `data/db/`, `features/<name>/`).
- [x] **R-003**: Inter font bundled as local asset in `assets/fonts/Inter-Regular.ttf` and configured in `pubspec.yaml` and `AppTheme`.
- [x] **R-004**: Material 3 theme (light + dark), teal/indigo palette, rounded 20 px cards (`AppTheme`, `AppColors`, `GlassCard`).
- [x] **R-005**: `go_router` navigation with 5-tab bottom navigation (`lib/core/router/app_router.dart`).
- [x] **R-006**: `lib/core/constants.dart` containing all formula constants, band thresholds, UUIDs, and default config values.
- [x] **R-007**: Hard rule verified by repo-wide grep: NO synthetic data, simulator, random generator, mock stream, or demo mode anywhere in `lib/`.
- [x] **R-008**: Non-diagnostic disclaimer shown on first launch (`OnboardingScreen`) and in `SettingsScreen`.
- [x] **R-009**: All data stays on-device (Drift SQLite + `SharedPreferences`); no accounts, no cloud.

## Milestone 2: Pure-Dart Domain Layer (F1–F16) & Unit Tests
- [x] **R-010**: Pure-Dart `domain/` layer (zero `package:flutter` imports verified by grep).
- [x] **R-011** to **R-026**: F1–F16 implemented in `lib/domain/pipeline/signal_pipeline.dart`, `step_detector.dart`, `calibration_processor.dart`.
- [x] **R-027**: Unit & property tests in `test/domain/signal_pipeline_test.dart` (8/8 passed).

## Milestone 3: Transports (BLE, Wi-Fi), Parsers & Connection Manager
- [x] **R-028**: `abstract class InsoleTransport` (`lib/data/transports/insole_transport.dart`).
- [x] **R-029**: BLE GATT transport (`lib/data/transports/ble_insole_transport.dart`).
- [x] **R-030** & **R-031**: Wi-Fi WebSocket + mDNS + SoftAP `forceWifiUsage(true)` (`lib/data/transports/wifi_insole_transport.dart`).
- [x] **R-032**: `AndroidManifest.xml` & `ios/Runner/Info.plist` permissions configured.
- [x] **R-033**: `TransportManager` with last-device persistence and 1s–30s exponential backoff (`lib/data/transports/transport_manager.dart`).
- [x] **R-034**: Parser & reconnect unit tests in `test/data/packet_parsers_test.dart` and `test/data/transport_manager_test.dart` (6/6 passed).

## Milestone 4: Database, Persistence & Calibration Wizard
- [x] **R-035**: Drift SQLite database (`lib/data/db/app_database.dart`, `tables.dart`, `app_database.g.dart`) persisting 1 Hz aggregates, sessions, calibrations, and alerts.
- [x] **R-036**: Raw 10 Hz ring buffer (last 10 min) in `SignalPipeline.rawBuffer`.
- [x] **R-037**: ARM persistence & 8-hour exponential decay (`SettingsRepository` + `SignalPipeline.applyCrossSessionDecay`).
- [x] **R-038**: 3-step Calibration Wizard (`lib/features/calibration/calibration_screen.dart`).

## Milestone 5: Alert Engine, Notifications & Haptics
- [x] **R-039** to **R-041**: 1 Hz `AlertEngine` (`lib/domain/alerts/alert_engine.dart`) + `NotificationService` (`lib/data/notifications/notification_service.dart`).
- [x] **R-042**: Hysteresis & confidence gate tests in `test/domain/alert_engine_test.dart` (2/2 passed).

## Milestone 6: Live Dashboard, Foot Heatmap & Gauge
- [x] **R-043** to **R-046**: `FlriGauge`, `FootHeatmap`, layer toggles, status chips, and empty state (`lib/features/live/`).
- [x] **R-047**: Widget tests (`test/widget_test.dart`, 2/2 passed) & golden test (`test/golden/foot_heatmap_golden_test.dart`, 1/1 passed).

## Milestone 7: Zones & Zone Detail
- [x] **R-048** & **R-049**: `ZonesScreen` and `ZoneDetailScreen` (`lib/features/zones/`).

## Milestone 8: Analysis Visuals & Insights
- [x] **R-050** & **R-051**: `AnalysisBody`, `AnalysisScreen`, and `InsightsGenerator` (`lib/features/analysis/`, `lib/domain/pipeline/insights_generator.dart`).

## Milestone 9: History, Exports, Replay & Alerts Screen
- [x] **R-052** to **R-055**: `HistoryScreen`, `SessionDetailScreen`, `CsvService`, `PdfReportService`, `ReplayInsoleTransport`, `AlertsScreen`.

## Milestone 10: Device, Settings, How It Works, Firmware & Docs
- [x] **R-056**: `DeviceScreen` (`lib/features/device/device_screen.dart`).
- [x] **R-057**: `HowItWorksScreen` with 6 static vector flowcharts & glossary (`lib/features/how_it_works/how_it_works_screen.dart`).
- [x] **R-058**: `SettingsScreen` (`lib/features/settings/settings_screen.dart`).
- [x] **R-059**: ESP32 firmware (`firmware/smart_insole_esp32/smart_insole_esp32.ino`, `config.h`, `README.md`).
- [x] **R-060**: `/docs/README.md` with setup, wiring, protocol specs, 6 Mermaid flowcharts, and metric explanations.
- [x] **R-061**: `dart format`, `flutter analyze` (0 issues), `flutter test` (19/19 passed), repo-wide grep clean.
