import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants.dart';
import '../../domain/models/pipeline_config.dart';

class AppSettingsState {
  const AppSettingsState({
    required this.disclaimerAccepted,
    required this.onboardingCompleted,
    required this.themeMode,
    required this.useFahrenheit,
    required this.notificationsEnabled,
    required this.quietHoursEnabled,
    required this.quietStartHour,
    required this.quietEndHour,
    required this.preferredTransport,
    required this.config,
  });

  factory AppSettingsState.defaults() {
    return const AppSettingsState(
      disclaimerAccepted: false,
      onboardingCompleted: false,
      themeMode: ThemeMode.system,
      useFahrenheit: false,
      notificationsEnabled: true,
      quietHoursEnabled: false,
      quietStartHour: 22,
      quietEndHour: 7,
      preferredTransport: 'ble',
      config: PipelineConfig(),
    );
  }

  final bool disclaimerAccepted;
  final bool onboardingCompleted;
  final ThemeMode themeMode;
  final bool useFahrenheit;
  final bool notificationsEnabled;
  final bool quietHoursEnabled;
  final int quietStartHour;
  final int quietEndHour;
  final String preferredTransport; // 'ble' or 'wifi'
  final PipelineConfig config;

  bool isWithinQuietHours(DateTime now) {
    if (!quietHoursEnabled) return false;
    final int h = now.hour;
    if (quietStartHour <= quietEndHour) {
      return h >= quietStartHour && h < quietEndHour;
    }
    return h >= quietStartHour || h < quietEndHour;
  }

  String formatTemp(double tempC) {
    if (useFahrenheit) {
      final double f = tempC * 9.0 / 5.0 + 32.0;
      return '${f.toStringAsFixed(1)} °F';
    }
    return '${tempC.toStringAsFixed(1)} °C';
  }

  AppSettingsState copyWith({
    bool? disclaimerAccepted,
    bool? onboardingCompleted,
    ThemeMode? themeMode,
    bool? useFahrenheit,
    bool? notificationsEnabled,
    bool? quietHoursEnabled,
    int? quietStartHour,
    int? quietEndHour,
    String? preferredTransport,
    PipelineConfig? config,
  }) {
    return AppSettingsState(
      disclaimerAccepted: disclaimerAccepted ?? this.disclaimerAccepted,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      themeMode: themeMode ?? this.themeMode,
      useFahrenheit: useFahrenheit ?? this.useFahrenheit,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietStartHour: quietStartHour ?? this.quietStartHour,
      quietEndHour: quietEndHour ?? this.quietEndHour,
      preferredTransport: preferredTransport ?? this.preferredTransport,
      config: config ?? this.config,
    );
  }
}

class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String _kDisclaimer = 'disclaimer_accepted';
  static const String _kOnboarding = 'onboarding_completed';
  static const String _kTheme = 'theme_mode';
  static const String _kFahrenheit = 'use_fahrenheit';
  static const String _kNotif = 'notifications_enabled';
  static const String _kQuietOn = 'quiet_hours_enabled';
  static const String _kQuietStart = 'quiet_start_hour';
  static const String _kQuietEnd = 'quiet_end_hour';
  static const String _kTransport = 'preferred_transport';
  static const String _kConfig = 'pipeline_config_json';
  static const String _kArmValues = 'persisted_arm_values';
  static const String _kArmSavedAt = 'persisted_arm_saved_at_ms';

  AppSettingsState load() {
    final String themeStr = _prefs.getString(_kTheme) ?? 'system';
    final ThemeMode mode = ThemeMode.values.firstWhere(
      (ThemeMode m) => m.name == themeStr,
      orElse: () => ThemeMode.system,
    );

    PipelineConfig cfg = const PipelineConfig();
    final String? cfgRaw = _prefs.getString(_kConfig);
    if (cfgRaw != null && cfgRaw.isNotEmpty) {
      try {
        final Map<String, dynamic> m =
            jsonDecode(cfgRaw) as Map<String, dynamic>;
        cfg = PipelineConfig(
          theta:
              (m['theta'] as num?)?.toDouble() ??
              InsoleConstants.exposureThresholdTheta,
          thetaR:
              (m['thetaR'] as num?)?.toDouble() ??
              InsoleConstants.recoveryThresholdThetaR,
          e0: (m['e0'] as num?)?.toDouble() ?? InsoleConstants.defaultE0,
          kappa:
              (m['kappa'] as num?)?.toDouble() ?? InsoleConstants.defaultKappa,
          kA: (m['kA'] as num?)?.toDouble() ?? InsoleConstants.defaultKa,
          tauRecSeconds:
              (m['tauRecSeconds'] as num?)?.toDouble() ??
              InsoleConstants.defaultTauRecSeconds,
          tauSlowSeconds:
              (m['tauSlowSeconds'] as num?)?.toDouble() ??
              InsoleConstants.defaultTauSlowSeconds,
          bandModerateMin:
              (m['bandModerateMin'] as num?)?.toDouble() ??
              InsoleConstants.bandModerateMin,
          bandHighMin:
              (m['bandHighMin'] as num?)?.toDouble() ??
              InsoleConstants.bandHighMin,
          alertEscalateN:
              (m['alertEscalateN'] as num?)?.toInt() ??
              InsoleConstants.defaultAlertEscalateN,
          alertRecoverM:
              (m['alertRecoverM'] as num?)?.toInt() ??
              InsoleConstants.defaultAlertRecoverM,
          level2HapticRepeatMinutes:
              (m['level2HapticRepeatMinutes'] as num?)?.toInt() ??
              InsoleConstants.alertLevel2HapticRepeatMinutes,
          isLeftFoot: (m['isLeftFoot'] as bool?) ?? false,
        );
      } catch (_) {}
    }

    return AppSettingsState(
      disclaimerAccepted: _prefs.getBool(_kDisclaimer) ?? false,
      onboardingCompleted: _prefs.getBool(_kOnboarding) ?? false,
      themeMode: mode,
      useFahrenheit: _prefs.getBool(_kFahrenheit) ?? false,
      notificationsEnabled: _prefs.getBool(_kNotif) ?? true,
      quietHoursEnabled: _prefs.getBool(_kQuietOn) ?? false,
      quietStartHour: _prefs.getInt(_kQuietStart) ?? 22,
      quietEndHour: _prefs.getInt(_kQuietEnd) ?? 7,
      preferredTransport: _prefs.getString(_kTransport) ?? 'ble',
      config: cfg,
    );
  }

  Future<void> save(AppSettingsState state) async {
    await _prefs.setBool(_kDisclaimer, state.disclaimerAccepted);
    await _prefs.setBool(_kOnboarding, state.onboardingCompleted);
    await _prefs.setString(_kTheme, state.themeMode.name);
    await _prefs.setBool(_kFahrenheit, state.useFahrenheit);
    await _prefs.setBool(_kNotif, state.notificationsEnabled);
    await _prefs.setBool(_kQuietOn, state.quietHoursEnabled);
    await _prefs.setInt(_kQuietStart, state.quietStartHour);
    await _prefs.setInt(_kQuietEnd, state.quietEndHour);
    await _prefs.setString(_kTransport, state.preferredTransport);

    final PipelineConfig c = state.config;
    await _prefs.setString(
      _kConfig,
      jsonEncode(<String, dynamic>{
        'theta': c.theta,
        'thetaR': c.thetaR,
        'e0': c.e0,
        'kappa': c.kappa,
        'kA': c.kA,
        'tauRecSeconds': c.tauRecSeconds,
        'tauSlowSeconds': c.tauSlowSeconds,
        'bandModerateMin': c.bandModerateMin,
        'bandHighMin': c.bandHighMin,
        'alertEscalateN': c.alertEscalateN,
        'alertRecoverM': c.alertRecoverM,
        'level2HapticRepeatMinutes': c.level2HapticRepeatMinutes,
        'isLeftFoot': c.isLeftFoot,
      }),
    );
  }

  Future<void> saveArmState(List<double> armValues, DateTime savedAt) async {
    await _prefs.setString(_kArmValues, jsonEncode(armValues));
    await _prefs.setInt(_kArmSavedAt, savedAt.millisecondsSinceEpoch);
  }

  (List<double> arm, Duration gap)? loadArmState() {
    final String? raw = _prefs.getString(_kArmValues);
    final int? savedAtMs = _prefs.getInt(_kArmSavedAt);
    if (raw == null || savedAtMs == null) return null;
    try {
      final List<double> vals = (jsonDecode(raw) as List<dynamic>)
          .map((dynamic e) => (e as num).toDouble())
          .toList();
      if (vals.length != 5) return null;
      final Duration gap = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(savedAtMs),
      );
      return (vals, gap.isNegative ? Duration.zero : gap);
    } catch (_) {
      return null;
    }
  }
}
