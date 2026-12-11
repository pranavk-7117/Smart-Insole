import '../../core/constants.dart';
import '../models/activity_state.dart';
import '../models/alert_event.dart';
import '../models/analytics_snapshot.dart';
import '../models/pipeline_config.dart';
import '../models/zone.dart';

class HysteresisState {
  int currentLevel = 0; // 0 = Normal, 1 = Advisory, 2 = Warning
  int upCount = 0;
  int downCount = 0;
}

class AlertTickResult {
  const AlertTickResult({
    required this.events,
    required this.globalLevel,
    required this.zoneLevels,
    required this.shouldTriggerHaptic,
  });

  final List<AlertEvent> events;
  final int globalLevel;
  final List<int> zoneLevels;
  final bool shouldTriggerHaptic;
}

/// Pure-Dart 1 Hz Alert Engine with per-zone and global hysteresis, confidence
/// gating, cooldowns, snooze, and level-2 haptic repeat (Section 7).
class AlertEngine {
  AlertEngine({PipelineConfig? config})
    : _config = config ?? const PipelineConfig();

  PipelineConfig _config;

  final HysteresisState _globalState = HysteresisState();
  final List<HysteresisState> _zoneStates = List<HysteresisState>.generate(
    5,
    (_) => HysteresisState(),
  );

  final Map<String, DateTime> _lastAlertTime = <String, DateTime>{};
  DateTime? _snoozedUntil;
  DateTime? _lastLevel2HapticTime;
  bool _calibrationNoticeEmitted = false;
  int _eventCounter = 0;

  int get globalLevel => _globalState.currentLevel;
  List<int> get zoneLevels =>
      _zoneStates.map((HysteresisState s) => s.currentLevel).toList();
  bool get isSnoozed =>
      _snoozedUntil != null && DateTime.now().isBefore(_snoozedUntil!);

  void updateConfig(PipelineConfig config) {
    _config = config;
  }

  void snooze({
    DateTime? now,
    Duration duration = const Duration(
      minutes: InsoleConstants.alertSnoozeMinutes,
    ),
  }) {
    _snoozedUntil = (now ?? DateTime.now()).add(duration);
  }

  void clearSnooze() {
    _snoozedUntil = null;
  }

  /// Evaluates one 1 Hz tick against [snapshot].
  AlertTickResult evaluateTick(
    AnalyticsSnapshot snapshot, {
    required DateTime now,
    required bool isCalibrated,
  }) {
    final List<AlertEvent> emitted = <AlertEvent>[];
    bool triggerHaptic = false;

    final bool snoozed = _snoozedUntil != null && now.isBefore(_snoozedUntil!);

    // 1. Per-zone candidate levels & hysteresis (track state silently; emit consolidated alert below)
    ZoneId? escalatedZone;
    int escalatedZoneLevel = 0;
    for (int i = 0; i < 5; i++) {
      final int cand = _zoneCandidateLevel(
        rho: snapshot.zoneRiskRho[i],
        ptrMin: snapshot.ptrMinutes[i],
      );
      final int prevLevel = _zoneStates[i].currentLevel;
      final bool escalated = _stepHysteresis(
        state: _zoneStates[i],
        candidate: cand,
        confidence: snapshot.confidence,
      );

      if (escalated &&
          _zoneStates[i].currentLevel > prevLevel &&
          _zoneStates[i].currentLevel > escalatedZoneLevel) {
        escalatedZone = ZoneId.fromIndex(i);
        escalatedZoneLevel = _zoneStates[i].currentLevel;
      }
    }

    // 2. Global candidate level (max of zones, FLRI, PTR)
    int globalCand = _flriLevel(snapshot.flri);
    final int ptrLvl = _ptrLevel(snapshot.minPtrMinutes);
    if (ptrLvl > globalCand) globalCand = ptrLvl;
    for (int i = 0; i < 5; i++) {
      final int zCand = _zoneCandidateLevel(
        rho: snapshot.zoneRiskRho[i],
        ptrMin: snapshot.ptrMinutes[i],
      );
      if (zCand > globalCand) globalCand = zCand;
    }

    // Low confidence gate notice when candidate wants to escalate
    if (globalCand > _globalState.currentLevel &&
        snapshot.confidence <= InsoleConstants.alertConfidenceGate) {
      if (_canEmit('low_conf', now, cooldownSeconds: 600)) {
        emitted.add(
          _buildEvent(
            now: now,
            severity: AlertSeverity.info,
            type: AlertType.lowConfidence,
            zone: null,
            title: 'Low signal quality',
            message:
                'Signal confidence is ${(snapshot.confidence * 100).round()}%. Holding alerts until signal is clear.',
            suggestedAction:
                'Check insole placement, connection, or run Calibration.',
            snapshot: snapshot,
          ),
        );
      }
    }

    final int prevGlobal = _globalState.currentLevel;
    final bool globalEscalated = _stepHysteresis(
      state: _globalState,
      candidate: globalCand,
      confidence: snapshot.confidence,
    );

    // Emit ONE consolidated alert only for High Load (lvl == 2) or low PTR (ptrLvl >= 1).
    // Normal Moderate standing/walking (lvl == 1 with safe PTR) stays quiet so it never spams.
    if (!snoozed &&
        ((globalEscalated && _globalState.currentLevel > prevGlobal) ||
            escalatedZone != null)) {
      final int lvl = (globalEscalated && _globalState.currentLevel > prevGlobal)
          ? _globalState.currentLevel
          : escalatedZoneLevel;
      final ZoneId targetZone = escalatedZone ?? snapshot.worstZone;
      final String key = 'load_${targetZone.code}_$lvl';
      if ((lvl >= 2 || ptrLvl >= 1) && _canEmit(key, now, cooldownSeconds: 300)) {
        emitted.add(
          _buildEvent(
            now: now,
            severity: AlertSeverity.fromLevel(lvl),
            type: ptrLvl >= lvl ? AlertType.ptr : AlertType.zoneLoad,
            zone: targetZone,
            title: lvl == 2
                ? 'High Load on ${targetZone.label}'
                : 'Elevated Load on ${targetZone.label}',
            message:
                'Foot Load Index ${snapshot.flri.round()} • '
                'Est. time to risk: ${snapshot.formattedPtr}.',
            suggestedAction: targetZone.suggestedOffloadAction,
            snapshot: snapshot,
          ),
        );
      }
      if (lvl == 2) {
        triggerHaptic = true;
        _lastLevel2HapticTime = now;
      }
    } else if (_globalState.currentLevel == 2 && !snoozed) {
      // Repeat haptic every N minutes while still level 2
      final int repeatMin = _config.level2HapticRepeatMinutes;
      if (repeatMin > 0 &&
          (_lastLevel2HapticTime == null ||
              now.difference(_lastLevel2HapticTime!).inMinutes >= repeatMin)) {
        triggerHaptic = true;
        _lastLevel2HapticTime = now;
      }
    }

    // 3. Context & system alerts (F16 + saturation + calibration, quiet cooldowns)
    if (snapshot.warmthNotice &&
        !snoozed &&
        _canEmit('warmth', now, cooldownSeconds: 600)) {
      emitted.add(
        _buildEvent(
          now: now,
          severity: AlertSeverity.info,
          type: AlertType.warmth,
          zone: null,
          title: 'Warmth vs your baseline',
          message:
              'Insole temperature is +${snapshot.deltaT.toStringAsFixed(1)} °C '
              'above your baseline for over 60 s.',
          suggestedAction:
              'Consider pausing briefly to check footwear ventilation and rest your foot.',
          snapshot: snapshot,
        ),
      );
    }

    if (snapshot.moistureNotice &&
        !snoozed &&
        _canEmit('moisture', now, cooldownSeconds: 600)) {
      emitted.add(
        _buildEvent(
          now: now,
          severity: AlertSeverity.info,
          type: AlertType.moisture,
          zone: null,
          title: 'Sustained moisture notice',
          message: 'Moisture has been detected continuously for over 10 min.',
          suggestedAction:
              'Consider airing out your footwear or changing to dry socks.',
          snapshot: snapshot,
        ),
      );
    }

    for (int i = 0; i < 5; i++) {
      if (snapshot.saturatedZones[i] && _globalState.currentLevel < 2) {
        final ZoneId z = ZoneId.fromIndex(i);
        if (_canEmit('sat_${z.code}', now, cooldownSeconds: 600)) {
          emitted.add(
            _buildEvent(
              now: now,
              severity: AlertSeverity.info,
              type: AlertType.sensorSaturation,
              zone: z,
              title: '${z.label} sensor saturated',
              message:
                  '${z.label} reading stayed near maximum for >5 s.',
              suggestedAction:
                  'Check sensor seating or consider shifting weight off ${z.label.toLowerCase()}.',
              snapshot: snapshot,
            ),
          );
        }
      }
    }

    if (!isCalibrated && !_calibrationNoticeEmitted) {
      _calibrationNoticeEmitted = true;
      emitted.add(
        _buildEvent(
          now: now,
          severity: AlertSeverity.info,
          type: AlertType.calibrationMissing,
          zone: null,
          title: 'Calibration recommended',
          message:
              'Using default baseline values until you complete a quick calibration.',
          suggestedAction:
              'Open More -> Calibration for personalized pressure thresholds.',
          snapshot: snapshot,
        ),
      );
    }

    return AlertTickResult(
      events: emitted,
      globalLevel: _globalState.currentLevel,
      zoneLevels: zoneLevels,
      shouldTriggerHaptic: triggerHaptic,
    );
  }

  /// Emits a link-lost alert if disconnected > 10 s during an active session.
  AlertEvent? evaluateLinkLost({
    required DateTime now,
    required Duration disconnectedDuration,
    AnalyticsSnapshot? lastSnapshot,
  }) {
    if (disconnectedDuration.inSeconds <=
        InsoleConstants.linkLostAlertSeconds) {
      return null;
    }
    if (!_canEmit('link_lost', now)) return null;
    _eventCounter++;
    return AlertEvent(
      id: 'evt_${now.millisecondsSinceEpoch}_$_eventCounter',
      timestamp: now,
      severity: AlertSeverity.advisory,
      type: AlertType.linkLost,
      zone: null,
      title: 'Insole link lost',
      message: 'No packets received for ${disconnectedDuration.inSeconds} s.',
      suggestedAction:
          'Check that the ESP32 insole is powered on and within Bluetooth/Wi-Fi range.',
      flri: lastSnapshot?.flri ?? 0.0,
      ptrMinutes: lastSnapshot?.minPtrMinutes ?? double.infinity,
      activity: lastSnapshot?.activity ?? ActivityState.rest,
    );
  }

  bool _stepHysteresis({
    required HysteresisState state,
    required int candidate,
    required double confidence,
  }) {
    if (candidate > state.currentLevel) {
      state.upCount++;
      state.downCount = 0;
      if (state.upCount >= _config.alertEscalateN &&
          confidence > InsoleConstants.alertConfidenceGate) {
        state.currentLevel = candidate;
        state.upCount = 0;
        return true;
      }
    } else if (candidate < state.currentLevel) {
      state.downCount++;
      state.upCount = 0;
      if (state.downCount >= _config.alertRecoverM) {
        state.currentLevel = (state.currentLevel - 1).clamp(0, 2);
        state.downCount = 0;
      }
    } else {
      state.upCount = 0;
      state.downCount = 0;
    }
    return false;
  }

  int _zoneCandidateLevel({required double rho, required double ptrMin}) {
    int lvl = 0;
    if (rho >= _config.bandHighMin) {
      lvl = 2;
    } else if (rho >= _config.bandModerateMin) {
      lvl = 1;
    }
    final int pLvl = _ptrLevel(ptrMin);
    return pLvl > lvl ? pLvl : lvl;
  }

  int _flriLevel(double flri) {
    if (flri >= _config.bandHighMin) return 2;
    if (flri >= _config.bandModerateMin) return 1;
    return 0;
  }

  int _ptrLevel(double ptrMin) {
    if (ptrMin < InsoleConstants.ptrWarnMinutes) return 2;
    if (ptrMin < InsoleConstants.ptrAdvisoryMinutes) return 1;
    return 0;
  }

  bool _canEmit(
    String key,
    DateTime now, {
    int cooldownSeconds = InsoleConstants.alertCooldownSeconds,
  }) {
    final DateTime? last = _lastAlertTime[key];
    if (last != null && now.difference(last).inSeconds < cooldownSeconds) {
      return false;
    }
    _lastAlertTime[key] = now;
    return true;
  }

  AlertEvent _buildEvent({
    required DateTime now,
    required AlertSeverity severity,
    required AlertType type,
    required ZoneId? zone,
    required String title,
    required String message,
    required String suggestedAction,
    required AnalyticsSnapshot snapshot,
  }) {
    _eventCounter++;
    return AlertEvent(
      id: 'evt_${now.millisecondsSinceEpoch}_$_eventCounter',
      timestamp: now,
      severity: severity,
      type: type,
      zone: zone,
      title: title,
      message: message,
      suggestedAction: suggestedAction,
      flri: snapshot.flri,
      ptrMinutes: snapshot.minPtrMinutes,
      activity: snapshot.activity,
    );
  }

  void reset() {
    _globalState.currentLevel = 0;
    _globalState.upCount = 0;
    _globalState.downCount = 0;
    for (final HysteresisState s in _zoneStates) {
      s.currentLevel = 0;
      s.upCount = 0;
      s.downCount = 0;
    }
    _lastAlertTime.clear();
    _snoozedUntil = null;
    _lastLevel2HapticTime = null;
    _calibrationNoticeEmitted = false;
  }
}
