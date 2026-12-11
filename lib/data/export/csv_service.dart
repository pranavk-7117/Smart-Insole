import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/models/activity_state.dart';
import '../../domain/models/sensor_reading.dart';
import '../db/app_database.dart';

/// Exports real-session telemetry to CSV and imports exported CSVs for replay.
class CsvService {
  CsvService._();

  static const List<String> replayHeaders = <String>[
    'tsMs',
    'seq',
    'fsr0',
    'fsr1',
    'fsr2',
    'fsr3',
    'fsr4',
    'tempC',
    'wet',
    'act',
    'flri',
    'ptrMin',
  ];

  /// Exports 1 Hz session samples to a CSV file in the app documents directory.
  /// Also reconstructs approximate raw FSR values from smoothed `s_mean` if
  /// raw 10 Hz readings are not passed, or exports raw 10 Hz readings directly.
  static Future<File> exportSessionSamples({
    required int sessionId,
    required List<TelemetrySample> samples,
  }) async {
    final List<List<dynamic>> rows = <List<dynamic>>[replayHeaders];
    int seq = 0;
    for (final TelemetrySample s in samples) {
      final List<double> sMean = AppDatabase.decodeDoubleList(s.sMeanJson);
      final List<int> approxRaw = sMean
          .map((double v) => (v * 4095.0).round().clamp(0, 4095))
          .toList();
      rows.add(<dynamic>[
        s.timestamp.millisecondsSinceEpoch,
        seq++,
        approxRaw[0],
        approxRaw[1],
        approxRaw[2],
        approxRaw[3],
        approxRaw[4],
        s.tempC.toStringAsFixed(2),
        s.wet,
        s.activityCode,
        s.flri.toStringAsFixed(2),
        s.ptrMin < 0 ? 'Stable' : s.ptrMin.toStringAsFixed(1),
      ]);
    }

    final String csvStr = const ListToCsvConverter().convert(rows);
    final Directory dir = await getApplicationDocumentsDirectory();
    final File out = File(
      p.join(dir.path, 'smart_insole_session_$sessionId.csv'),
    );
    return out.writeAsString(csvStr);
  }

  /// Parses an exported session CSV into [SensorReading]s for replay.
  static List<SensorReading> parseReplayCsv(String csvContent) {
    final List<List<dynamic>> rows = const CsvToListConverter(
      eol: '\n',
    ).convert(csvContent.replaceAll('\r\n', '\n'));
    if (rows.length < 2) return <SensorReading>[];

    final List<SensorReading> readings = <SensorReading>[];
    for (int i = 1; i < rows.length; i++) {
      final List<dynamic> row = rows[i];
      if (row.length < 10) continue;
      final int tsMs = _toInt(row[0]);
      final int seq = _toInt(row[1]) & 0xFFFF;
      final List<int> fsr = <int>[
        _toInt(row[2]).clamp(0, 4095),
        _toInt(row[3]).clamp(0, 4095),
        _toInt(row[4]).clamp(0, 4095),
        _toInt(row[5]).clamp(0, 4095),
        _toInt(row[6]).clamp(0, 4095),
      ];
      final double tempC = _toDouble(row[7]);
      final int wet = _toInt(row[8]) > 0 ? 1 : 0;
      final ActivityState act = ActivityState.fromCode(_toInt(row[9]));

      final SensorReading r = SensorReading(
        tsMs: tsMs,
        seq: seq,
        rawFsr: fsr,
        tempC: tempC,
        wet: wet,
        activity: act,
      );
      if (r.isValid) readings.add(r);
    }
    return readings;
  }

  static int _toInt(dynamic v) =>
      v is num ? v.toInt() : int.tryParse(v.toString().trim()) ?? 0;

  static double _toDouble(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse(v.toString().trim()) ?? 30.0;
}
