import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_insole/data/transports/insole_transport.dart';
import 'package:smart_insole/data/transports/transport_manager.dart';
import 'package:smart_insole/domain/models/sensor_reading.dart';

class _FakeTransport implements InsoleTransport {
  _FakeTransport({required this.failFirstAttempts});

  int failFirstAttempts;
  int connectAttempts = 0;
  final StreamController<SensorReading> _readings =
      StreamController<SensorReading>.broadcast();
  final StreamController<LinkStatus> _status =
      StreamController<LinkStatus>.broadcast();

  @override
  TransportKind get kind => TransportKind.wifi;

  @override
  Stream<SensorReading> get readings => _readings.stream;

  @override
  Stream<LinkStatus> get status => _status.stream;

  @override
  Future<void> connect(InsoleEndpoint endpoint) async {
    connectAttempts++;
    if (connectAttempts <= failFirstAttempts) {
      _status.add(
        LinkStatus(
          state: LinkState.error,
          kind: kind,
          deviceId: endpoint.id,
          deviceName: endpoint.name,
          message: 'Simulated transient error',
        ),
      );
      throw Exception('Connection failed');
    }
    _status.add(
      LinkStatus(
        state: LinkState.connected,
        kind: kind,
        deviceId: endpoint.id,
        deviceName: endpoint.name,
      ),
    );
  }

  @override
  Future<void> disconnect() async {
    _status.add(LinkStatus(state: LinkState.disconnected, kind: kind));
  }

  @override
  Future<void> sendCommand(InsoleCommand command) async {}

  @override
  Future<void> dispose() async {
    await _readings.close();
    await _status.close();
  }
}

void main() {
  test(
    'TransportManager reconnects with backoff after transient failure',
    () async {
      int attempts = 0;
      final TransportManager manager = TransportManager(
        transportFactory: (_) {
          attempts++;
          return _FakeTransport(failFirstAttempts: attempts == 1 ? 1 : 0);
        },
      );

      final List<LinkState> seenStates = <LinkState>[];
      final StreamSubscription<LinkStatus> sub = manager.status.listen(
        (LinkStatus s) => seenStates.add(s.state),
      );

      await manager.connect(
        const InsoleEndpoint(
          kind: TransportKind.wifi,
          id: '192.168.4.1',
          name: 'SmartInsole-AP',
          isSoftAp: true,
        ),
      );

      // Allow microtasks for broadcast stream delivery
      await Future<void>.delayed(Duration.zero);
      // First attempt failed -> should schedule reconnect at 1s
      expect(seenStates, contains(LinkState.reconnecting));

      // Wait ~1.4s for the 1s backoff timer to fire and succeed
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      await Future<void>.delayed(Duration.zero);
      expect(attempts, 2);
      expect(seenStates, contains(LinkState.connected));
      expect(manager.currentStatus.state, LinkState.connected);

      await sub.cancel();
      await manager.dispose();
    },
  );
}
