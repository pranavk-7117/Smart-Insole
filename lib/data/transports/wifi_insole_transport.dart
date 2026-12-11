import 'dart:async';
import 'dart:io';

import 'package:multicast_dns/multicast_dns.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:wifi_iot/wifi_iot.dart';

import '../../core/constants.dart';
import '../../domain/models/sensor_reading.dart';
import 'insole_transport.dart';
import 'packet_parsers.dart';

/// Wi-Fi WebSocket transport for `ws://<ip>:81/` with mDNS & SoftAP support (Section 2B).
class WifiInsoleTransport implements InsoleTransport {
  WifiInsoleTransport();

  @override
  TransportKind get kind => TransportKind.wifi;

  final StreamController<SensorReading> _readingsCtrl =
      StreamController<SensorReading>.broadcast();
  final StreamController<LinkStatus> _statusCtrl =
      StreamController<LinkStatus>.broadcast();
  final LinkHealthTracker _health = LinkHealthTracker();

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _wsSub;
  Timer? _pingTimer;
  DateTime? _lastPingSentAt;
  int? _lastLatencyMs;
  bool _forcedSoftApRoute = false;
  bool _disposed = false;

  @override
  Stream<SensorReading> get readings => _readingsCtrl.stream;

  @override
  Stream<LinkStatus> get status => _statusCtrl.stream;

  /// Resolves `smartinsole.local` via mDNS and also returns SoftAP fallback endpoint.
  static Future<List<InsoleEndpoint>> discoverDevices({
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final List<InsoleEndpoint> found = <InsoleEndpoint>[];
    final MDnsClient client = MDnsClient();
    try {
      await client.start();
      await for (final IPAddressResourceRecord record
          in client
              .lookup<IPAddressResourceRecord>(
                ResourceRecordQuery.addressIPv4(InsoleConstants.wifiMdnsName),
              )
              .timeout(
                timeout,
                onTimeout: (EventSink<IPAddressResourceRecord> s) => s.close(),
              )) {
        found.add(
          InsoleEndpoint(
            kind: TransportKind.wifi,
            id: record.address.address,
            name: 'SmartInsole (${InsoleConstants.wifiMdnsName})',
          ),
        );
      }
    } catch (_) {
      // mDNS lookup may fail if not on same LAN; return SoftAP option below.
    } finally {
      client.stop();
    }

    // Always offer the ESP32 SoftAP endpoint as an explicit option
    found.add(
      const InsoleEndpoint(
        kind: TransportKind.wifi,
        id: InsoleConstants.wifiSoftApIp,
        name: '${InsoleConstants.wifiSoftApSsid} (SoftAP)',
        isSoftAp: true,
      ),
    );
    return found;
  }

  @override
  Future<void> connect(InsoleEndpoint endpoint) async {
    await _cleanup(emitDisconnected: false);
    _health.reset();

    if (!_disposed && !_statusCtrl.isClosed) {
      _statusCtrl.add(
        LinkStatus(
          state: LinkState.connecting,
          kind: TransportKind.wifi,
          deviceId: endpoint.id,
          deviceName: endpoint.name,
        ),
      );
    }

    try {
      if (Platform.isAndroid &&
          (endpoint.isSoftAp || endpoint.id == InsoleConstants.wifiSoftApIp)) {
        try {
          await WiFiForIoTPlugin.forceWifiUsage(true);
          _forcedSoftApRoute = true;
          await Future<void>.delayed(const Duration(milliseconds: 250));
        } catch (_) {
          // Proceed anyway; some Android ROMs route 192.168.4.1 without forceWifiUsage
        }
      }

      final Uri uri = Uri.parse(
        'ws://${endpoint.id}:${InsoleConstants.wifiWebSocketPort}/',
      );
      final WebSocketChannel ch = WebSocketChannel.connect(uri);
      await ch.ready.timeout(const Duration(seconds: 8));
      _channel = ch;

      _wsSub = ch.stream.listen(
        (dynamic message) {
          if (_disposed || message is! String) return;
          final WifiFrameParseResult res = PacketParsers.parseWifiFrame(
            message,
          );
          if (res.isPong && _lastPingSentAt != null) {
            _lastLatencyMs = DateTime.now()
                .difference(_lastPingSentAt!)
                .inMilliseconds;
            return;
          }
          if (res.reading != null) {
            final SensorReading reading = res.reading!;
            _health.recordPacket(reading.seq);
            if (!_readingsCtrl.isClosed) _readingsCtrl.add(reading);
            if (!_statusCtrl.isClosed) {
              _statusCtrl.add(
                LinkStatus(
                  state: LinkState.connected,
                  kind: TransportKind.wifi,
                  deviceId: endpoint.id,
                  deviceName: endpoint.name,
                  packetsPerSec: _health.packetsPerSec,
                  dropPct: _health.dropPct,
                  latencyMs: _lastLatencyMs,
                ),
              );
            }
          }
        },
        onError: (Object error) {
          if (_disposed || _statusCtrl.isClosed) return;
          _statusCtrl.add(
            LinkStatus(
              state: LinkState.error,
              kind: TransportKind.wifi,
              deviceId: endpoint.id,
              deviceName: endpoint.name,
              message: error.toString(),
            ),
          );
        },
        onDone: () {
          if (_disposed || _statusCtrl.isClosed) return;
          _statusCtrl.add(
            LinkStatus(
              state: LinkState.disconnected,
              kind: TransportKind.wifi,
              deviceId: endpoint.id,
              deviceName: endpoint.name,
              message: 'WebSocket closed',
            ),
          );
        },
      );

      _pingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        sendCommand(const PingCommand());
      });

      _statusCtrl.add(
        LinkStatus(
          state: LinkState.connected,
          kind: TransportKind.wifi,
          deviceId: endpoint.id,
          deviceName: endpoint.name,
        ),
      );
    } catch (e) {
      _statusCtrl.add(
        LinkStatus(
          state: LinkState.error,
          kind: TransportKind.wifi,
          deviceId: endpoint.id,
          deviceName: endpoint.name,
          message: e.toString(),
        ),
      );
      rethrow;
    }
  }

  @override
  Future<void> sendCommand(InsoleCommand command) async {
    final WebSocketChannel? ch = _channel;
    if (ch == null) return;
    if (command is HapticCommand) {
      ch.sink.add(PacketParsers.encodeWifiHaptic(command.durationMs));
    } else if (command is PingCommand) {
      _lastPingSentAt = DateTime.now();
      ch.sink.add(PacketParsers.encodeWifiPing());
    }
  }

  @override
  Future<void> disconnect() => _cleanup(emitDisconnected: true);

  Future<void> _cleanup({required bool emitDisconnected}) async {
    _pingTimer?.cancel();
    _pingTimer = null;
    await _wsSub?.cancel();
    _wsSub = null;
    await _channel?.sink.close();
    _channel = null;

    if (_forcedSoftApRoute && Platform.isAndroid) {
      try {
        await WiFiForIoTPlugin.forceWifiUsage(false);
      } catch (_) {}
      _forcedSoftApRoute = false;
    }

    if (emitDisconnected && !_disposed && !_statusCtrl.isClosed) {
      _statusCtrl.add(
        const LinkStatus(
          state: LinkState.disconnected,
          kind: TransportKind.wifi,
        ),
      );
    }
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _cleanup(emitDisconnected: false);
    await _readingsCtrl.close();
    await _statusCtrl.close();
  }
}
