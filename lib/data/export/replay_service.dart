import 'dart:async';

import '../../domain/models/sensor_reading.dart';
import '../transports/insole_transport.dart';

/// Replays a previously exported real-session CSV through the exact same
/// [InsoleTransport] / [SignalPipeline] path at 1x, 2x, or 4x speed.
class ReplayInsoleTransport implements InsoleTransport {
  ReplayInsoleTransport({
    required List<SensorReading> readings,
    this.speedMultiplier = 1.0,
    this.label = 'CSV Replay',
  }) : _source = readings;

  final List<SensorReading> _source;
  double speedMultiplier;
  final String label;

  @override
  TransportKind get kind => TransportKind.replay;

  final StreamController<SensorReading> _readingsCtrl =
      StreamController<SensorReading>.broadcast();
  final StreamController<LinkStatus> _statusCtrl =
      StreamController<LinkStatus>.broadcast();

  bool _running = false;
  int _index = 0;
  Timer? _timer;

  @override
  Stream<SensorReading> get readings => _readingsCtrl.stream;

  @override
  Stream<LinkStatus> get status => _statusCtrl.stream;

  @override
  Future<void> connect(InsoleEndpoint endpoint) async {
    _running = true;
    _index = 0;
    _statusCtrl.add(
      LinkStatus(
        state: LinkState.connected,
        kind: TransportKind.replay,
        deviceName: label,
        deviceId: endpoint.id,
        packetsPerSec: 10.0 * speedMultiplier,
      ),
    );
    _scheduleNext();
  }

  void setSpeed(double multiplier) {
    speedMultiplier = multiplier;
  }

  void _scheduleNext() {
    if (!_running || _index >= _source.length) {
      if (_index >= _source.length) {
        disconnect();
      }
      return;
    }

    final SensorReading current = _source[_index];
    _readingsCtrl.add(current);
    _statusCtrl.add(
      LinkStatus(
        state: LinkState.connected,
        kind: TransportKind.replay,
        deviceName: label,
        packetsPerSec: 10.0 * speedMultiplier,
      ),
    );
    _index++;

    if (_index >= _source.length) {
      disconnect();
      return;
    }

    final int deltaMs = (_source[_index].tsMs - current.tsMs).clamp(50, 2000);
    final int scaledMs = (deltaMs / speedMultiplier).round().clamp(15, 2000);
    _timer = Timer(Duration(milliseconds: scaledMs), _scheduleNext);
  }

  @override
  Future<void> sendCommand(InsoleCommand command) async {
    // No-op during CSV replay
  }

  @override
  Future<void> disconnect() async {
    _running = false;
    _timer?.cancel();
    _timer = null;
    if (!_statusCtrl.isClosed) {
      _statusCtrl.add(
        const LinkStatus(
          state: LinkState.disconnected,
          kind: TransportKind.replay,
        ),
      );
    }
  }

  @override
  Future<void> dispose() async {
    await disconnect();
    await _readingsCtrl.close();
    await _statusCtrl.close();
  }
}
