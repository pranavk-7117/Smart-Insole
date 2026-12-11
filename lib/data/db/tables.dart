import 'package:drift/drift.dart';

class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime().nullable()();
  TextColumn get transportKind => text()();
  TextColumn get deviceName => text()();
  BoolColumn get isLeftFoot => boolean().withDefault(const Constant(false))();
  BoolColumn get isReplay => boolean().withDefault(const Constant(false))();
  IntColumn get totalSteps => integer().withDefault(const Constant(0))();
}

/// 1 Hz aggregate telemetry samples.
class TelemetrySamples extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(Sessions, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get timestamp => dateTime()();
  // JSON-encoded 5-element arrays for compact, indexed 1 Hz storage
  TextColumn get sMeanJson => text()();
  TextColumn get sMaxJson => text()();
  TextColumn get uJson => text()();
  TextColumn get rhoJson => text()();
  TextColumn get armJson => text()();
  TextColumn get pei60Json => text()();
  TextColumn get sbJson => text()();
  TextColumn get priJson => text()();
  RealColumn get flri => real()();
  RealColumn get ptrMin => real()(); // -1.0 encodes infinity ("Stable")
  RealColumn get tempC => real()();
  IntColumn get wet => integer()();
  IntColumn get activityCode => integer()();
  RealColumn get copX => real()();
  RealColumn get copY => real()();
  RealColumn get cadenceSpm => real()();
}

class AlertRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer().nullable().references(
    Sessions,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get eventId => text()();
  DateTimeColumn get timestamp => dateTime()();
  IntColumn get severityLevel => integer()();
  TextColumn get alertType => text()();
  IntColumn get zoneIndex => integer().nullable()();
  TextColumn get title => text()();
  TextColumn get message => text()();
  TextColumn get suggestedAction => text()();
  RealColumn get flri => real()();
  RealColumn get ptrMin => real()();
  IntColumn get activityCode => integer()();
  BoolColumn get acknowledged => boolean().withDefault(const Constant(false))();
}

class CalibrationRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get calibratedAt => dateTime()();
  TextColumn get zeroOffsetsJson => text()();
  TextColumn get baselineBJson => text()();
  RealColumn get baselineTempC => real()();
  RealColumn get progress => real()();
  TextColumn get unloadedFlagsJson => text()();
  TextColumn get standingProfileJson => text()();
  BoolColumn get isLeftFoot => boolean().withDefault(const Constant(false))();
}
