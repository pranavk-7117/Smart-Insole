import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/models/activity_state.dart';
import '../../domain/models/alert_event.dart';
import '../../domain/models/calibration_profile.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: <Type>[Sessions, TelemetrySamples, AlertRecords, CalibrationRecords],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  // ---- Sessions ----
  Future<int> createSession({
    required String transportKind,
    required String deviceName,
    required bool isLeftFoot,
    bool isReplay = false,
  }) {
    return into(sessions).insert(
      SessionsCompanion.insert(
        startTime: DateTime.now(),
        transportKind: transportKind,
        deviceName: deviceName,
        isLeftFoot: Value<bool>(isLeftFoot),
        isReplay: Value<bool>(isReplay),
      ),
    );
  }

  Future<void> closeSession(int sessionId, {required int totalSteps}) {
    return (update(
      sessions,
    )..where((Sessions t) => t.id.equals(sessionId))).write(
      SessionsCompanion(
        endTime: Value<DateTime?>(DateTime.now()),
        totalSteps: Value<int>(totalSteps),
      ),
    );
  }

  Future<List<Session>> listSessions() {
    return (select(sessions)..orderBy(<OrderingTerm Function(Sessions)>[
          (Sessions t) => OrderingTerm.desc(t.startTime),
        ]))
        .get();
  }

  Future<void> deleteAllData() async {
    await transaction(() async {
      await delete(telemetrySamples).go();
      await delete(alertRecords).go();
      await delete(sessions).go();
      await delete(calibrationRecords).go();
    });
  }

  // ---- 1 Hz Telemetry ----
  Future<int> insertTelemetrySample({
    required int sessionId,
    required DateTime timestamp,
    required List<double> sMean,
    required List<double> sMax,
    required List<double> u,
    required List<double> rho,
    required List<double> arm,
    required List<double> pei60,
    required List<double> sb,
    required List<double> pri,
    required double flri,
    required double ptrMin,
    required double tempC,
    required int wet,
    required int activityCode,
    required double copX,
    required double copY,
    required double cadenceSpm,
  }) {
    return into(telemetrySamples).insert(
      TelemetrySamplesCompanion.insert(
        sessionId: sessionId,
        timestamp: timestamp,
        sMeanJson: jsonEncode(sMean),
        sMaxJson: jsonEncode(sMax),
        uJson: jsonEncode(u),
        rhoJson: jsonEncode(rho),
        armJson: jsonEncode(arm),
        pei60Json: jsonEncode(pei60),
        sbJson: jsonEncode(sb),
        priJson: jsonEncode(pri),
        flri: flri,
        ptrMin: ptrMin.isInfinite ? -1.0 : ptrMin,
        tempC: tempC,
        wet: wet,
        activityCode: activityCode,
        copX: copX,
        copY: copY,
        cadenceSpm: cadenceSpm,
      ),
    );
  }

  Future<List<TelemetrySample>> getSessionSamples(int sessionId) {
    return (select(telemetrySamples)
          ..where((TelemetrySamples t) => t.sessionId.equals(sessionId))
          ..orderBy(<OrderingTerm Function(TelemetrySamples)>[
            (TelemetrySamples t) => OrderingTerm.asc(t.timestamp),
          ]))
        .get();
  }

  // ---- Alerts ----
  Future<int> insertAlert(AlertEvent event, {int? sessionId}) {
    return into(alertRecords).insert(
      AlertRecordsCompanion.insert(
        sessionId: Value<int?>(sessionId),
        eventId: event.id,
        timestamp: event.timestamp,
        severityLevel: event.severity.level,
        alertType: event.type.name,
        zoneIndex: Value<int?>(event.zone?.idx),
        title: event.title,
        message: event.message,
        suggestedAction: event.suggestedAction,
        flri: event.flri,
        ptrMin: event.ptrMinutes.isInfinite ? -1.0 : event.ptrMinutes,
        activityCode: event.activity.code,
        acknowledged: Value<bool>(event.acknowledged),
      ),
    );
  }

  Future<List<AlertRecord>> listAlerts() {
    return (select(alertRecords)..orderBy(<OrderingTerm Function(AlertRecords)>[
          (AlertRecords t) => OrderingTerm.desc(t.timestamp),
        ]))
        .get();
  }

  Future<void> acknowledgeAlert(String eventId) {
    return (update(alertRecords)
          ..where((AlertRecords t) => t.eventId.equals(eventId)))
        .write(const AlertRecordsCompanion(acknowledged: Value<bool>(true)));
  }

  Future<void> acknowledgeAllAlerts() {
    return update(alertRecords)
        .write(const AlertRecordsCompanion(acknowledged: Value<bool>(true)));
  }

  // ---- Calibration ----
  Future<int> saveCalibration(CalibrationProfile profile) {
    return into(calibrationRecords).insert(
      CalibrationRecordsCompanion.insert(
        calibratedAt: profile.calibratedAt ?? DateTime.now(),
        zeroOffsetsJson: jsonEncode(profile.zeroOffsets),
        baselineBJson: jsonEncode(profile.baselineB),
        baselineTempC: profile.baselineTempC,
        progress: profile.calibrationProgress,
        unloadedFlagsJson: jsonEncode(profile.unloadedFlags),
        standingProfileJson: jsonEncode(profile.standingProfile),
        isLeftFoot: Value<bool>(profile.isLeftFoot),
      ),
    );
  }

  Future<CalibrationProfile?> latestCalibration() async {
    final List<CalibrationRecord> rows =
        await (select(calibrationRecords)
              ..orderBy(<OrderingTerm Function(CalibrationRecords)>[
                (CalibrationRecords t) => OrderingTerm.desc(t.calibratedAt),
              ])
              ..limit(1))
            .get();
    if (rows.isEmpty) return null;
    final CalibrationRecord r = rows.first;
    return CalibrationProfile(
      id: r.id,
      zeroOffsets: _decodeDoubles(r.zeroOffsetsJson),
      baselineB: _decodeDoubles(r.baselineBJson),
      baselineTempC: r.baselineTempC,
      calibrationProgress: r.progress,
      unloadedFlags: _decodeBools(r.unloadedFlagsJson),
      standingProfile: _decodeDoubles(r.standingProfileJson),
      calibratedAt: r.calibratedAt,
      isLeftFoot: r.isLeftFoot,
    );
  }

  Future<List<CalibrationProfile>> calibrationHistory() async {
    final List<CalibrationRecord> rows =
        await (select(calibrationRecords)
              ..orderBy(<OrderingTerm Function(CalibrationRecords)>[
                (CalibrationRecords t) => OrderingTerm.desc(t.calibratedAt),
              ]))
            .get();
    return rows
        .map(
          (CalibrationRecord r) => CalibrationProfile(
            id: r.id,
            zeroOffsets: _decodeDoubles(r.zeroOffsetsJson),
            baselineB: _decodeDoubles(r.baselineBJson),
            baselineTempC: r.baselineTempC,
            calibrationProgress: r.progress,
            unloadedFlags: _decodeBools(r.unloadedFlagsJson),
            standingProfile: _decodeDoubles(r.standingProfileJson),
            calibratedAt: r.calibratedAt,
            isLeftFoot: r.isLeftFoot,
          ),
        )
        .toList();
  }

  static List<double> _decodeDoubles(String raw) =>
      (jsonDecode(raw) as List<dynamic>)
          .map((dynamic e) => (e as num).toDouble())
          .toList();

  static List<bool> _decodeBools(String raw) =>
      (jsonDecode(raw) as List<dynamic>).map((dynamic e) => e as bool).toList();

  static List<double> decodeDoubleList(String raw) => _decodeDoubles(raw);

  static ActivityState decodeActivity(int code) => ActivityState.fromCode(code);
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final Directory dbFolder = await getApplicationDocumentsDirectory();
    final File file = File(p.join(dbFolder.path, 'smart_insole.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
