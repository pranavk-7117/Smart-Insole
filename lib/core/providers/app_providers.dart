import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/db/app_database.dart';
import '../../data/export/replay_service.dart';
import '../../data/notifications/notification_service.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/transports/ble_insole_transport.dart';
import '../../data/transports/insole_transport.dart';
import '../../data/transports/transport_manager.dart';
import '../../data/transports/wifi_insole_transport.dart';
import '../../domain/alerts/alert_engine.dart';
import '../../domain/models/alert_event.dart';
import '../../domain/models/analytics_snapshot.dart';
import '../../domain/models/calibration_profile.dart';
import '../../domain/models/sensor_reading.dart';
import '../../domain/models/zone.dart';
import '../../domain/pipeline/signal_pipeline.dart';
import '../constants.dart';

export '../../data/repositories/settings_repository.dart' show AppSettingsState;

final sharedPreferencesProvider = Provider<SharedPreferences>((Ref ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main()');
});

final appDatabaseProvider = Provider<AppDatabase>((Ref ref) {
  final AppDatabase db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final notificationServiceProvider = Provider<NotificationService>((Ref ref) {
  return NotificationService();
});

final settingsRepositoryProvider = Provider<SettingsRepository>((Ref ref) {
  return SettingsRepository(ref.watch(sharedPreferencesProvider));
});

class SettingsNotifier extends StateNotifier<AppSettingsState> {
  SettingsNotifier(this._repo) : super(_repo.load());

  final SettingsRepository _repo;

  Future<void> update(AppSettingsState next) async {
    state = next;
    await _repo.save(next);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettingsState>((Ref ref) {
      return SettingsNotifier(ref.watch(settingsRepositoryProvider));
    });

final calibrationProvider =
    StateNotifierProvider<CalibrationNotifier, CalibrationProfile>((Ref ref) {
      return CalibrationNotifier(ref.watch(appDatabaseProvider));
    });

class CalibrationNotifier extends StateNotifier<CalibrationProfile> {
  CalibrationNotifier(this._db) : super(CalibrationProfile.uncalibrated()) {
    loadLatest();
  }

  final AppDatabase _db;

  Future<void> loadLatest() async {
    final CalibrationProfile? latest = await _db.latestCalibration();
    if (latest != null) {
      state = latest;
    }
  }

  Future<void> save(CalibrationProfile profile) async {
    await _db.saveCalibration(profile);
    state = profile;
  }

  Future<void> reset() async {
    state = CalibrationProfile.uncalibrated(isLeftFoot: state.isLeftFoot);
  }
}

class LiveSessionState {
  const LiveSessionState({
    this.linkStatus = const LinkStatus(state: LinkState.disconnected),
    this.latestSnapshot,
    this.copTrail = const <(double x, double y)>[],
    this.recentSnapshots = const <AnalyticsSnapshot>[],
    this.activeAlerts = const <AlertEvent>[],
    this.bannerAlert,
    this.isReplay = false,
    this.replaySpeed = 1.0,
    this.activeSessionId,
    this.globalAlertLevel = 0,
  });

  final LinkStatus linkStatus;
  final AnalyticsSnapshot? latestSnapshot;
  final List<(double x, double y)> copTrail;
  final List<AnalyticsSnapshot> recentSnapshots;
  final List<AlertEvent> activeAlerts;
  final AlertEvent? bannerAlert;
  final bool isReplay;
  final double replaySpeed;
  final int? activeSessionId;
  final int globalAlertLevel;

  LiveSessionState copyWith({
    LinkStatus? linkStatus,
    AnalyticsSnapshot? latestSnapshot,
    List<(double x, double y)>? copTrail,
    List<AnalyticsSnapshot>? recentSnapshots,
    List<AlertEvent>? activeAlerts,
    AlertEvent? bannerAlert,
    bool clearBanner = false,
    bool? isReplay,
    double? replaySpeed,
    int? activeSessionId,
    bool clearSessionId = false,
    int? globalAlertLevel,
  }) {
    return LiveSessionState(
      linkStatus: linkStatus ?? this.linkStatus,
      latestSnapshot: latestSnapshot ?? this.latestSnapshot,
      copTrail: copTrail ?? this.copTrail,
      recentSnapshots: recentSnapshots ?? this.recentSnapshots,
      activeAlerts: activeAlerts ?? this.activeAlerts,
      bannerAlert: clearBanner ? null : (bannerAlert ?? this.bannerAlert),
      isReplay: isReplay ?? this.isReplay,
      replaySpeed: replaySpeed ?? this.replaySpeed,
      activeSessionId: clearSessionId
          ? null
          : (activeSessionId ?? this.activeSessionId),
      globalAlertLevel: globalAlertLevel ?? this.globalAlertLevel,
    );
  }
}

final liveSessionProvider =
    StateNotifierProvider<LiveSessionNotifier, LiveSessionState>((Ref ref) {
      final SettingsRepository settingsRepo = ref.watch(
        settingsRepositoryProvider,
      );
      final AppDatabase db = ref.watch(appDatabaseProvider);
      final NotificationService notifs = ref.watch(notificationServiceProvider);
      final AppSettingsState settings = ref.read(settingsProvider);
      final CalibrationProfile cal = ref.read(calibrationProvider);

      final TransportManager manager = TransportManager(
        prefs: ref.watch(sharedPreferencesProvider),
        transportFactory: (TransportKind kind) {
          switch (kind) {
            case TransportKind.ble:
              return BleInsoleTransport();
            case TransportKind.wifi:
              return WifiInsoleTransport();
            case TransportKind.replay:
              throw StateError('Replay uses ReplayInsoleTransport directly');
          }
        },
      );

      final (List<double>, Duration)? savedArm = settingsRepo.loadArmState();
      final SignalPipeline pipeline = SignalPipeline(
        calibration: cal,
        config: settings.config,
        initialArm: savedArm?.$1,
      );
      if (savedArm != null) {
        pipeline.applyCrossSessionDecay(savedArm.$2);
      }

      final AlertEngine alertEngine = AlertEngine(config: settings.config);

      final LiveSessionNotifier notifier = LiveSessionNotifier(
        ref: ref,
        transportManager: manager,
        pipeline: pipeline,
        alertEngine: alertEngine,
        db: db,
        settingsRepo: settingsRepo,
        notifications: notifs,
      );

      ref.listen<AppSettingsState>(settingsProvider, (
        _,
        AppSettingsState next,
      ) {
        pipeline.updateConfig(next.config);
        alertEngine.updateConfig(next.config);
      });

      ref.listen<CalibrationProfile>(calibrationProvider, (
        _,
        CalibrationProfile next,
      ) {
        pipeline.updateCalibration(next);
      });

      return notifier;
    });

class LiveSessionNotifier extends StateNotifier<LiveSessionState> {
  LiveSessionNotifier({
    required Ref ref,
    required TransportManager transportManager,
    required SignalPipeline pipeline,
    required AlertEngine alertEngine,
    required AppDatabase db,
    required SettingsRepository settingsRepo,
    required NotificationService notifications,
  }) : _ref = ref,
       _manager = transportManager,
       _pipeline = pipeline,
       _alertEngine = alertEngine,
       _db = db,
       _settingsRepo = settingsRepo,
       _notifications = notifications,
       super(const LiveSessionState()) {
    _init();
  }

  final Ref _ref;
  final TransportManager _manager;
  final SignalPipeline _pipeline;
  final AlertEngine _alertEngine;
  final AppDatabase _db;
  final SettingsRepository _settingsRepo;
  final NotificationService _notifications;

  StreamSubscription<SensorReading>? _readingSub;
  StreamSubscription<LinkStatus>? _statusSub;
  Timer? _analytics1HzTimer;
  DateTime _lastUiEmit = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime? _disconnectedSince;
  ReplayInsoleTransport? _replayTransport;

  // 1 Hz accumulation for mean/max s_i
  final List<double> _sSum = List<double>.filled(5, 0.0);
  final List<double> _sMax = List<double>.filled(5, 0.0);
  int _sCount = 0;

  TransportManager get transportManager => _manager;
  SignalPipeline get pipeline => _pipeline;

  void _init() {
    _readingSub = _manager.readings.listen(_onReading);
    _statusSub = _manager.status.listen(_onLinkStatus);

    _analytics1HzTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _on1HzTick(),
    );

    _loadInitialAlerts();
  }

  Future<void> _loadInitialAlerts() async {
    final List<AlertRecord> rows = await _db.listAlerts();
    // Keep up to 100 recent alerts in memory state
    final List<AlertEvent> events = rows.take(100).map((AlertRecord r) {
      return AlertEvent(
        id: r.eventId,
        timestamp: r.timestamp,
        severity: AlertSeverity.fromLevel(r.severityLevel),
        type: AlertType.values.firstWhere(
          (AlertType t) => t.name == r.alertType,
          orElse: () => AlertType.zoneLoad,
        ),
        zone: r.zoneIndex != null ? ZoneId.fromIndex(r.zoneIndex!) : null,
        title: r.title,
        message: r.message,
        suggestedAction: r.suggestedAction,
        flri: r.flri,
        ptrMinutes: r.ptrMin < 0 ? double.infinity : r.ptrMin,
        activity: AppDatabase.decodeActivity(r.activityCode),
        acknowledged: r.acknowledged,
      );
    }).toList();
    state = state.copyWith(activeAlerts: events);
  }

  void _onLinkStatus(LinkStatus status) async {
    state = state.copyWith(linkStatus: status);
    if (status.isConnected) {
      _disconnectedSince = null;
      if (state.activeSessionId == null && !state.isReplay) {
        final int sessionId = await _db.createSession(
          transportKind: status.kind?.name ?? 'unknown',
          deviceName: status.deviceName ?? 'SmartInsole',
          isLeftFoot: _ref.read(settingsProvider).config.isLeftFoot,
        );
        state = state.copyWith(activeSessionId: sessionId);
      }
    } else if (status.state == LinkState.disconnected ||
        status.state == LinkState.reconnecting) {
      _disconnectedSince ??= DateTime.now();
    }
  }

  void _onReading(SensorReading reading) {
    if (!reading.isValid) return;
    final AnalyticsSnapshot snap = _pipeline.processReading(reading);

    for (int i = 0; i < 5; i++) {
      _sSum[i] += snap.smoothedS[i];
      _sMax[i] = math.max(_sMax[i], snap.smoothedS[i]);
    }
    _sCount++;

    final DateTime now = DateTime.now();
    if (now.difference(_lastUiEmit).inMilliseconds >= 95) {
      _lastUiEmit = now;
      final List<(double, double)> trail = List<(double, double)>.from(
        state.copTrail,
      )..add((snap.copX, snap.copY));
      if (trail.length > 25) {
        trail.removeRange(0, trail.length - 25);
      }
      state = state.copyWith(latestSnapshot: snap, copTrail: trail);
    }
  }

  Future<void> _on1HzTick() async {
    final DateTime now = DateTime.now();
    final AnalyticsSnapshot? snap = state.latestSnapshot;

    // Check link lost > 10s
    if (!state.linkStatus.isConnected &&
        state.activeSessionId != null &&
        _disconnectedSince != null) {
      final AlertEvent? lostEvt = _alertEngine.evaluateLinkLost(
        now: now,
        disconnectedDuration: now.difference(_disconnectedSince!),
        lastSnapshot: snap,
      );
      if (lostEvt != null) {
        await _recordAlert(lostEvt);
      }
    }

    if (snap == null || (!state.linkStatus.isConnected && !state.isReplay)) {
      return;
    }

    if (kDebugMode) {
      debugPrint(
        '[Insole 1Hz] act=${snap.activity.label} raw=${snap.rawFsr} '
        'u=${snap.relativeU.map((double v) => v.toStringAsFixed(2)).toList()} '
        'rho=${snap.zoneRiskRho.map((double v) => v.round()).toList()} '
        'flri=${snap.flri.toStringAsFixed(1)} cal=${_pipeline.calibration.isCalibrated}',
      );
    }

    // 1. Alert engine tick
    final AlertTickResult res = _alertEngine.evaluateTick(
      snap,
      now: now,
      isCalibrated: _pipeline.calibration.isCalibrated,
    );

    for (final AlertEvent evt in res.events) {
      await _recordAlert(evt);
    }

    if (res.shouldTriggerHaptic && !state.isReplay) {
      await sendHaptic(durationMs: 400);
    }

    // 2. Append 1 Hz snapshot for live charts (keep last 3600 = 1h)
    final List<AnalyticsSnapshot> history = List<AnalyticsSnapshot>.from(
      state.recentSnapshots,
    )..add(snap);
    if (history.length > 3600) {
      history.removeRange(0, history.length - 3600);
    }

    state = state.copyWith(
      recentSnapshots: history,
      globalAlertLevel: res.globalLevel,
    );

    // 3. Persist 1 Hz aggregate + ARM state (skip DB write during replay)
    final int? sessionId = state.activeSessionId;
    if (sessionId != null && !state.isReplay && _sCount > 0) {
      final List<double> sMean = List<double>.generate(
        5,
        (int i) => _sSum[i] / _sCount,
      );
      final List<double> sMax = List<double>.from(_sMax);
      for (int i = 0; i < 5; i++) {
        _sSum[i] = 0.0;
        _sMax[i] = 0.0;
      }
      _sCount = 0;

      await _db.insertTelemetrySample(
        sessionId: sessionId,
        timestamp: now,
        sMean: sMean,
        sMax: sMax,
        u: snap.relativeU,
        rho: snap.zoneRiskRho,
        arm: snap.armA,
        pei60: snap.pei60,
        sb: snap.stressBudgetPct,
        pri: snap.pri,
        flri: snap.flri,
        ptrMin: snap.minPtrMinutes,
        tempC: snap.tempC,
        wet: snap.wet,
        activityCode: snap.activity.code,
        copX: snap.copX,
        copY: snap.copY,
        cadenceSpm: snap.cadenceSpm,
      );
      await _settingsRepo.saveArmState(_pipeline.currentArm, now);
    }
  }

  Future<void> _recordAlert(AlertEvent event) async {
    final List<AlertEvent> nextAlerts = <AlertEvent>[
      event,
      ...state.activeAlerts,
    ];
    if (nextAlerts.length > 200) {
      nextAlerts.removeRange(200, nextAlerts.length);
    }
    state = state.copyWith(
      activeAlerts: nextAlerts,
      bannerAlert: event.severity != AlertSeverity.info ? event : null,
    );

    await _db.insertAlert(event, sessionId: state.activeSessionId);

    final AppSettingsState settings = _ref.read(settingsProvider);
    // Only send OS push notifications for Warning/Advisory (never spam Info notices)
    if (event.severity != AlertSeverity.info &&
        settings.notificationsEnabled &&
        !settings.isWithinQuietHours(event.timestamp)) {
      await _notifications.showAlert(event);
    }
  }

  Future<void> connect(InsoleEndpoint endpoint) async {
    await stopReplay();
    await _manager.connect(endpoint);
  }

  Future<void> disconnect() async {
    await stopReplay();
    final int? sessionId = state.activeSessionId;
    if (sessionId != null) {
      await _db.closeSession(
        sessionId,
        totalSteps: state.latestSnapshot?.stepCount ?? 0,
      );
    }
    await _manager.disconnect();
    state = state.copyWith(clearSessionId: true);
  }

  Future<void> startReplay(List<SensorReading> readings, String label) async {
    await disconnect();
    _pipeline.resetSession();
    _alertEngine.reset();

    final ReplayInsoleTransport replay = ReplayInsoleTransport(
      readings: readings,
      speedMultiplier: state.replaySpeed,
      label: label,
    );
    _replayTransport = replay;

    await _readingSub?.cancel();
    await _statusSub?.cancel();
    _readingSub = replay.readings.listen(_onReading);
    _statusSub = replay.status.listen((LinkStatus s) {
      state = state.copyWith(linkStatus: s);
    });

    state = state.copyWith(
      isReplay: true,
      recentSnapshots: <AnalyticsSnapshot>[],
      copTrail: <(double, double)>[],
    );
    await replay.connect(
      InsoleEndpoint(kind: TransportKind.replay, id: 'csv', name: label),
    );
  }

  void setReplaySpeed(double speed) {
    _replayTransport?.setSpeed(speed);
    state = state.copyWith(replaySpeed: speed);
  }

  Future<void> stopReplay() async {
    if (!state.isReplay && _replayTransport == null) return;
    await _replayTransport?.dispose();
    _replayTransport = null;

    await _readingSub?.cancel();
    await _statusSub?.cancel();
    _readingSub = _manager.readings.listen(_onReading);
    _statusSub = _manager.status.listen(_onLinkStatus);

    state = state.copyWith(
      isReplay: false,
      linkStatus: const LinkStatus(state: LinkState.disconnected),
    );
  }

  Future<void> sendHaptic({int durationMs = 300}) async {
    await _manager.sendCommand(HapticCommand(durationMs: durationMs));
  }

  void dismissBanner() {
    state = state.copyWith(clearBanner: true);
  }

  void snoozeAlerts() {
    _alertEngine.snooze(
      duration: const Duration(minutes: InsoleConstants.alertSnoozeMinutes),
    );
    state = state.copyWith(clearBanner: true);
  }

  Future<void> acknowledgeAlert(String eventId) async {
    await _db.acknowledgeAlert(eventId);
    state = state.copyWith(
      activeAlerts: state.activeAlerts
          .map(
            (AlertEvent e) =>
                e.id == eventId ? e.copyWith(acknowledged: true) : e,
          )
          .toList(),
    );
  }

  Future<void> acknowledgeAllAlerts() async {
    await _db.acknowledgeAllAlerts();
    state = state.copyWith(
      activeAlerts: state.activeAlerts
          .map((AlertEvent e) => e.copyWith(acknowledged: true))
          .toList(),
      clearBanner: true,
    );
  }

  @override
  void dispose() {
    _analytics1HzTimer?.cancel();
    _readingSub?.cancel();
    _statusSub?.cancel();
    _replayTransport?.dispose();
    _manager.dispose();
    super.dispose();
  }
}
