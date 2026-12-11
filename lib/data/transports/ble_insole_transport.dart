import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../core/constants.dart';
import '../../domain/models/sensor_reading.dart';
import 'insole_transport.dart';
import 'packet_parsers.dart';

/// BLE GATT transport for ESP32 "SmartInsole" (Section 2A).
class BleInsoleTransport implements InsoleTransport {
  BleInsoleTransport();

  @override
  TransportKind get kind => TransportKind.ble;

  final StreamController<SensorReading> _readingsCtrl =
      StreamController<SensorReading>.broadcast();
  final StreamController<LinkStatus> _statusCtrl =
      StreamController<LinkStatus>.broadcast();

  final LinkHealthTracker _health = LinkHealthTracker();

  BluetoothDevice? _device;
  BluetoothCharacteristic? _controlChar;
  StreamSubscription<List<int>>? _notifySub;
  StreamSubscription<BluetoothConnectionState>? _connSub;
  Timer? _rssiTimer;
  int? _lastRssi;
  bool _disposed = false;
  bool _connectedOnce = false;

  @override
  Stream<SensorReading> get readings => _readingsCtrl.stream;

  @override
  Stream<LinkStatus> get status => _statusCtrl.stream;

  /// Scans for BLE devices without OS-level UUID filter so devices whose
  /// 128-bit UUID is in the scan response are still discovered, then
  /// prioritizes "SmartInsole" / matching service UUID in the returned list.
  static Stream<List<InsoleEndpoint>> scanForDevices({
    Duration timeout = const Duration(seconds: 8),
  }) async* {
    await FlutterBluePlus.startScan(timeout: timeout);
    await for (final List<ScanResult> results in FlutterBluePlus.scanResults) {
      final List<InsoleEndpoint> matched = <InsoleEndpoint>[];
      final List<InsoleEndpoint> namedOthers = <InsoleEndpoint>[];

      for (final ScanResult r in results) {
        final String pName = r.device.platformName;
        final String aName = r.advertisementData.advName;
        final String bestName = aName.isNotEmpty
            ? aName
            : (pName.isNotEmpty ? pName : r.device.remoteId.str);

        final bool isSmartInsole =
            pName.toLowerCase().contains('smartinsole') ||
                aName.toLowerCase().contains('smartinsole') ||
                r.advertisementData.serviceUuids.any(
                  (Guid g) =>
                      g.str.toLowerCase() ==
                      InsoleConstants.bleServiceUuid.toLowerCase(),
                );

        final InsoleEndpoint ep = InsoleEndpoint(
          kind: TransportKind.ble,
          id: r.device.remoteId.str,
          name: bestName,
          rssi: r.rssi,
        );

        if (isSmartInsole) {
          matched.add(ep);
        } else if (aName.isNotEmpty || pName.isNotEmpty) {
          namedOthers.add(ep);
        }
      }

      yield matched.isNotEmpty ? matched : namedOthers;
    }
  }

  static Future<void> stopScan() => FlutterBluePlus.stopScan();

  @override
  Future<void> connect(InsoleEndpoint endpoint) async {
    await _cleanup(emitDisconnected: false);
    _health.reset();
    _connectedOnce = false;

    if (!_disposed && !_statusCtrl.isClosed) {
      _statusCtrl.add(
        LinkStatus(
          state: LinkState.connecting,
          kind: TransportKind.ble,
          deviceId: endpoint.id,
          deviceName: endpoint.name,
        ),
      );
    }

    try {
      final BluetoothDevice device = BluetoothDevice.fromId(endpoint.id);
      _device = device;

      await device.connect(
        timeout: const Duration(seconds: 12),
        autoConnect: false,
      );

      _connSub = device.connectionState.listen((BluetoothConnectionState s) {
        if (s == BluetoothConnectionState.disconnected &&
            _connectedOnce &&
            !_disposed &&
            !_statusCtrl.isClosed) {
          _statusCtrl.add(
            LinkStatus(
              state: LinkState.disconnected,
              kind: TransportKind.ble,
              deviceId: endpoint.id,
              deviceName: endpoint.name,
              message: 'BLE disconnected',
            ),
          );
        }
      });

      final List<BluetoothService> services = await device.discoverServices();
      BluetoothCharacteristic? notifyChar;
      BluetoothCharacteristic? ctrlChar;

      for (final BluetoothService svc in services) {
        if (svc.uuid.str.toLowerCase() ==
            InsoleConstants.bleServiceUuid.toLowerCase()) {
          for (final BluetoothCharacteristic c in svc.characteristics) {
            final String uuid = c.uuid.str.toLowerCase();
            if (uuid == InsoleConstants.bleDataNotifyUuid.toLowerCase()) {
              notifyChar = c;
            } else if (uuid ==
                InsoleConstants.bleControlWriteUuid.toLowerCase()) {
              ctrlChar = c;
            }
          }
        }
      }

      if (notifyChar == null) {
        throw StateError('SmartInsole BLE notify characteristic not found');
      }

      _controlChar = ctrlChar;
      await notifyChar.setNotifyValue(true);

      _notifySub = notifyChar.onValueReceived.listen((List<int> bytes) {
        if (_disposed) return;
        final SensorReading? reading = PacketParsers.parseBlePacket(bytes);
        if (reading != null) {
          _health.recordPacket(reading.seq);
          if (!_readingsCtrl.isClosed) _readingsCtrl.add(reading);
          if (!_statusCtrl.isClosed) {
            _statusCtrl.add(
              LinkStatus(
                state: LinkState.connected,
                kind: TransportKind.ble,
                deviceId: endpoint.id,
                deviceName: endpoint.name,
                packetsPerSec: _health.packetsPerSec,
                dropPct: _health.dropPct,
                rssi: _lastRssi,
              ),
            );
          }
        }
      });

      _rssiTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
        try {
          _lastRssi = await device.readRssi();
        } catch (_) {}
      });

      _connectedOnce = true;
      if (!_disposed && !_statusCtrl.isClosed) {
        _statusCtrl.add(
          LinkStatus(
            state: LinkState.connected,
            kind: TransportKind.ble,
            deviceId: endpoint.id,
            deviceName: endpoint.name,
            rssi: _lastRssi,
          ),
        );
      }
    } catch (e) {
      if (!_disposed && !_statusCtrl.isClosed) {
        _statusCtrl.add(
          LinkStatus(
            state: LinkState.error,
            kind: TransportKind.ble,
            deviceId: endpoint.id,
            deviceName: endpoint.name,
            message: e.toString(),
          ),
        );
      }
      rethrow;
    }
  }

  @override
  Future<void> sendCommand(InsoleCommand command) async {
    final BluetoothCharacteristic? ctrl = _controlChar;
    if (ctrl == null) return;
    if (command is HapticCommand) {
      final List<int> payload = PacketParsers.encodeBleHaptic(
        command.durationMs,
      );
      await ctrl.write(payload, withoutResponse: false);
    }
  }

  @override
  Future<void> disconnect() => _cleanup(emitDisconnected: true);

  Future<void> _cleanup({required bool emitDisconnected}) async {
    _connectedOnce = false;
    _rssiTimer?.cancel();
    _rssiTimer = null;
    await _notifySub?.cancel();
    _notifySub = null;
    await _connSub?.cancel();
    _connSub = null;
    _controlChar = null;
    final BluetoothDevice? dev = _device;
    _device = null;
    if (dev != null) {
      try {
        await dev.disconnect();
      } catch (_) {}
    }
    if (emitDisconnected && !_disposed && !_statusCtrl.isClosed) {
      _statusCtrl.add(
        const LinkStatus(state: LinkState.disconnected, kind: TransportKind.ble),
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
