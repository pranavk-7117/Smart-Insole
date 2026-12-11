import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_insole/data/transports/packet_parsers.dart';
import 'package:smart_insole/domain/models/activity_state.dart';
import 'package:smart_insole/domain/models/sensor_reading.dart';

void main() {
  group('PacketParsers BLE & Wi-Fi', () {
    test('parseBlePacket decodes 16-byte little-endian packet accurately', () {
      final ByteData bd = ByteData(16);
      bd.setUint16(0, 1200, Endian.little); // BT
      bd.setUint16(2, 2400, Endian.little); // MF
      bd.setUint16(4, 800, Endian.little); // LF
      bd.setUint16(6, 300, Endian.little); // MID
      bd.setUint16(8, 3500, Endian.little); // HEEL
      bd.setInt16(10, 3452, Endian.little); // 34.52 C
      bd.setUint8(12, 1); // wet
      bd.setUint8(13, 2); // walk
      bd.setUint16(14, 512, Endian.little); // seq

      final SensorReading? r = PacketParsers.parseBlePacket(
        bd.buffer.asUint8List(),
        receivedAtMs: 99999,
      );

      expect(r, isNotNull);
      expect(r!.rawFsr, equals(<int>[1200, 2400, 800, 300, 3500]));
      expect(r.tempC, closeTo(34.52, 1e-6));
      expect(r.wet, 1);
      expect(r.activity, ActivityState.walk);
      expect(r.seq, 512);
      expect(r.tsMs, 99999);
    });

    test('parseBlePacket rejects wrong length or out-of-range ADC', () {
      expect(PacketParsers.parseBlePacket(<int>[1, 2, 3]), isNull);

      final ByteData badAdc = ByteData(16);
      badAdc.setUint16(0, 4096, Endian.little);
      expect(PacketParsers.parseBlePacket(badAdc.buffer.asUint8List()), isNull);
    });

    test('parseWifiFrame decodes valid JSON, pong, and rejects malformed', () {
      final WifiFrameParseResult ok = PacketParsers.parseWifiFrame(
        '{"seq":123,"ms":456789,"fsr":[100,200,300,400,500],"temp":34.52,"wet":0,"act":2}',
      );
      expect(ok.reading, isNotNull);
      expect(ok.reading!.seq, 123);
      expect(ok.reading!.tsMs, 456789);
      expect(ok.reading!.rawFsr, equals(<int>[100, 200, 300, 400, 500]));
      expect(ok.reading!.tempC, closeTo(34.52, 1e-6));
      expect(ok.reading!.activity, ActivityState.walk);

      final WifiFrameParseResult pong = PacketParsers.parseWifiFrame(
        '{"type":"pong"}',
      );
      expect(pong.isPong, isTrue);

      final WifiFrameParseResult badJson = PacketParsers.parseWifiFrame(
        '{not json',
      );
      expect(badJson.reading, isNull);
      expect(badJson.error, isNotNull);

      final WifiFrameParseResult badRange = PacketParsers.parseWifiFrame(
        '{"seq":1,"ms":1,"fsr":[5000,0,0,0,0],"temp":30,"wet":0,"act":0}',
      );
      expect(badRange.reading, isNull);
    });

    test('LinkHealthTracker detects seq gaps including 16-bit wraparound', () {
      final LinkHealthTracker tracker = LinkHealthTracker();
      final DateTime t0 = DateTime(2026, 11, 28, 12, 0, 0);
      tracker.recordPacket(65534, now: t0);
      tracker.recordPacket(
        65535,
        now: t0.add(const Duration(milliseconds: 100)),
      );
      // Skip seq 0 and 1 -> 2 dropped packets
      tracker.recordPacket(2, now: t0.add(const Duration(milliseconds: 400)));

      expect(tracker.totalDropped, 2);
      expect(tracker.dropPct, closeTo((2 / 5) * 100.0, 1e-6));
      expect(tracker.packetsPerSec, greaterThan(0.0));
    });

    test('Command encoders match protocol specs', () {
      expect(PacketParsers.encodeBleHaptic(300), equals(<int>[0x01, 3]));
      expect(PacketParsers.encodeWifiHaptic(300), '{"cmd":"haptic","ms":300}');
      expect(PacketParsers.encodeWifiPing(), '{"cmd":"ping"}');
    });
  });
}
