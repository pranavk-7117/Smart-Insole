import 'dart:convert';
import 'dart:typed_data';

import '../../domain/models/activity_state.dart';
import '../../domain/models/sensor_reading.dart';

class WifiFrameParseResult {
  const WifiFrameParseResult._({this.reading, this.isPong = false, this.error});

  factory WifiFrameParseResult.reading(SensorReading r) =>
      WifiFrameParseResult._(reading: r);
  factory WifiFrameParseResult.pong() =>
      const WifiFrameParseResult._(isPong: true);
  factory WifiFrameParseResult.malformed(String reason) =>
      WifiFrameParseResult._(error: reason);

  final SensorReading? reading;
  final bool isPong;
  final String? error;
}

/// Parsers for BLE 16-byte binary packets and Wi-Fi JSON frames (Section 2).
class PacketParsers {
  PacketParsers._();

  /// Parses the 16-byte little-endian BLE GATT packet:
  /// - 0..9:   5x uint16 raw ADC [BT, MF, LF, MID, HEEL]
  /// - 10..11: int16 temp * 100 (deg C)
  /// - 12:     uint8 wet
  /// - 13:     uint8 activity (0 rest, 1 stand, 2 walk)
  /// - 14..15: uint16 seq
  static SensorReading? parseBlePacket(List<int> bytes, {int? receivedAtMs}) {
    if (bytes.length != 16) return null;
    final Uint8List data = Uint8List.fromList(bytes);
    final ByteData bd = ByteData.sublistView(data);

    final List<int> fsr = <int>[
      bd.getUint16(0, Endian.little),
      bd.getUint16(2, Endian.little),
      bd.getUint16(4, Endian.little),
      bd.getUint16(6, Endian.little),
      bd.getUint16(8, Endian.little),
    ];
    final double tempC = bd.getInt16(10, Endian.little) / 100.0;
    final int wet = bd.getUint8(12);
    final int actCode = bd.getUint8(13);
    final int seq = bd.getUint16(14, Endian.little);

    final SensorReading reading = SensorReading(
      tsMs: receivedAtMs ?? DateTime.now().millisecondsSinceEpoch,
      seq: seq,
      rawFsr: fsr,
      tempC: tempC,
      wet: wet > 0 ? 1 : 0,
      activity: ActivityState.fromCode(actCode),
    );
    return reading.isValid ? reading : null;
  }

  /// Parses a Wi-Fi WebSocket JSON text frame:
  /// `{"seq":123,"ms":456789,"fsr":[r1,r2,r3,r4,r5],"temp":34.52,"wet":0,"act":2}`
  static WifiFrameParseResult parseWifiFrame(String rawText) {
    try {
      final dynamic decoded = jsonDecode(rawText);
      if (decoded is! Map<String, dynamic>) {
        return WifiFrameParseResult.malformed('Frame is not a JSON object');
      }
      if (decoded.containsKey('pong') || decoded['type'] == 'pong') {
        return WifiFrameParseResult.pong();
      }
      final dynamic seqRaw = decoded['seq'];
      final dynamic msRaw = decoded['ms'];
      final dynamic fsrRaw = decoded['fsr'];
      final dynamic tempRaw = decoded['temp'];
      final dynamic wetRaw = decoded['wet'];
      final dynamic actRaw = decoded['act'];

      if (seqRaw is! num ||
          msRaw is! num ||
          fsrRaw is! List ||
          fsrRaw.length != 5 ||
          tempRaw is! num ||
          wetRaw is! num ||
          actRaw is! num) {
        return WifiFrameParseResult.malformed('Missing or invalid fields');
      }

      final List<int> fsr = <int>[];
      for (final dynamic item in fsrRaw) {
        if (item is! num) {
          return WifiFrameParseResult.malformed('Non-numeric FSR element');
        }
        fsr.add(item.toInt());
      }

      final SensorReading reading = SensorReading(
        tsMs: msRaw.toInt(),
        seq: seqRaw.toInt() & 0xFFFF,
        rawFsr: fsr,
        tempC: tempRaw.toDouble(),
        wet: wetRaw.toInt() > 0 ? 1 : 0,
        activity: ActivityState.fromCode(actRaw.toInt()),
      );

      if (!reading.isValid) {
        return WifiFrameParseResult.malformed('Sensor values out of range');
      }
      return WifiFrameParseResult.reading(reading);
    } catch (e) {
      return WifiFrameParseResult.malformed('JSON parse error: $e');
    }
  }

  /// Encodes BLE haptic command: `[0x01, n]` where haptic runs for `n * 100 ms`.
  static List<int> encodeBleHaptic(int durationMs) {
    final int n = (durationMs / 100.0).round().clamp(1, 255);
    return <int>[0x01, n];
  }

  /// Encodes Wi-Fi JSON command.
  static String encodeWifiHaptic(int durationMs) =>
      jsonEncode(<String, dynamic>{'cmd': 'haptic', 'ms': durationMs});

  static String encodeWifiPing() =>
      jsonEncode(<String, dynamic>{'cmd': 'ping'});
}

/// Tracks sequence gaps (16-bit wraparound) and packet rate over a sliding window.
class LinkHealthTracker {
  final List<(DateTime at, int seq)> _window = <(DateTime, int)>[];
  int? _lastSeq;
  int _totalReceived = 0;
  int _totalDropped = 0;

  void recordPacket(int seq, {DateTime? now}) {
    final DateTime ts = now ?? DateTime.now();
    _totalReceived++;

    if (_lastSeq != null) {
      final int delta = (seq - _lastSeq!) & 0xFFFF;
      if (delta > 1 && delta < 1000) {
        _totalDropped += delta - 1;
      }
    }
    _lastSeq = seq;
    _window.add((ts, seq));

    final DateTime cutoff = ts.subtract(const Duration(seconds: 5));
    while (_window.isNotEmpty && _window.first.$1.isBefore(cutoff)) {
      _window.removeAt(0);
    }
  }

  double get packetsPerSec {
    if (_window.length < 2) return _window.length.toDouble();
    final double spanS =
        _window.last.$1.difference(_window.first.$1).inMilliseconds / 1000.0;
    if (spanS <= 0.05) return _window.length.toDouble();
    return (_window.length - 1) / spanS;
  }

  double get dropPct {
    final int totalExpected = _totalReceived + _totalDropped;
    if (totalExpected == 0) return 0.0;
    return (_totalDropped / totalExpected) * 100.0;
  }

  int get totalDropped => _totalDropped;

  void reset() {
    _window.clear();
    _lastSeq = null;
    _totalReceived = 0;
    _totalDropped = 0;
  }
}
