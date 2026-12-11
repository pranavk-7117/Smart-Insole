import '../../domain/models/sensor_reading.dart';

enum TransportKind { ble, wifi, replay }

enum LinkState {
  disconnected,
  scanning,
  connecting,
  connected,
  reconnecting,
  error,
}

class InsoleEndpoint {
  const InsoleEndpoint({
    required this.kind,
    required this.id,
    required this.name,
    this.rssi,
    this.isSoftAp = false,
  });

  final TransportKind kind;
  final String id; // BLE remoteId or Wi-Fi IP/host
  final String name;
  final int? rssi;
  final bool isSoftAp;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'kind': kind.name,
    'id': id,
    'name': name,
    'isSoftAp': isSoftAp,
  };

  factory InsoleEndpoint.fromJson(Map<String, dynamic> json) {
    final String kindStr = json['kind'] as String? ?? 'ble';
    return InsoleEndpoint(
      kind: TransportKind.values.firstWhere(
        (TransportKind k) => k.name == kindStr,
        orElse: () => TransportKind.ble,
      ),
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'SmartInsole',
      isSoftAp: json['isSoftAp'] as bool? ?? false,
    );
  }
}

class LinkStatus {
  const LinkStatus({
    required this.state,
    this.kind,
    this.deviceName,
    this.deviceId,
    this.packetsPerSec = 0.0,
    this.dropPct = 0.0,
    this.latencyMs,
    this.rssi,
    this.message,
  });

  final LinkState state;
  final TransportKind? kind;
  final String? deviceName;
  final String? deviceId;
  final double packetsPerSec;
  final double dropPct;
  final int? latencyMs;
  final int? rssi;
  final String? message;

  bool get isConnected => state == LinkState.connected;

  LinkStatus copyWith({
    LinkState? state,
    TransportKind? kind,
    String? deviceName,
    String? deviceId,
    double? packetsPerSec,
    double? dropPct,
    int? latencyMs,
    int? rssi,
    String? message,
  }) {
    return LinkStatus(
      state: state ?? this.state,
      kind: kind ?? this.kind,
      deviceName: deviceName ?? this.deviceName,
      deviceId: deviceId ?? this.deviceId,
      packetsPerSec: packetsPerSec ?? this.packetsPerSec,
      dropPct: dropPct ?? this.dropPct,
      latencyMs: latencyMs ?? this.latencyMs,
      rssi: rssi ?? this.rssi,
      message: message ?? this.message,
    );
  }
}

sealed class InsoleCommand {
  const InsoleCommand();
}

class HapticCommand extends InsoleCommand {
  const HapticCommand({this.durationMs = 300});
  final int durationMs;
}

class PingCommand extends InsoleCommand {
  const PingCommand();
}

/// Unified transport interface for BLE GATT, Wi-Fi WebSocket, and CSV Replay.
abstract class InsoleTransport {
  TransportKind get kind;
  Future<void> connect(InsoleEndpoint endpoint);
  Future<void> disconnect();
  Stream<SensorReading> get readings;
  Stream<LinkStatus> get status;
  Future<void> sendCommand(InsoleCommand command);
  Future<void> dispose();
}
