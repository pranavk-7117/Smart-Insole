import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants.dart';
import '../../domain/models/sensor_reading.dart';
import 'insole_transport.dart';

typedef TransportFactory = InsoleTransport Function(TransportKind kind);

/// Manages active [InsoleTransport], last-device persistence, and exponential
/// backoff auto-reconnect (1s to 30s).
class TransportManager {
  TransportManager({
    required TransportFactory transportFactory,
    SharedPreferences? prefs,
  }) : _transportFactory = transportFactory,
       _prefs = prefs;

  static const String _lastEndpointKey = 'last_insole_endpoint';

  final TransportFactory _transportFactory;
  final SharedPreferences? _prefs;

  final StreamController<SensorReading> _readingsCtrl =
      StreamController<SensorReading>.broadcast();
  final StreamController<LinkStatus> _statusCtrl =
      StreamController<LinkStatus>.broadcast();

  InsoleTransport? _activeTransport;
  InsoleEndpoint? _targetEndpoint;
  StreamSubscription<SensorReading>? _readingsSub;
  StreamSubscription<LinkStatus>? _statusSub;
  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  bool _manualDisconnect = false;

  LinkStatus _currentStatus = const LinkStatus(state: LinkState.disconnected);

  Stream<SensorReading> get readings => _readingsCtrl.stream;
  Stream<LinkStatus> get status => _statusCtrl.stream;
  LinkStatus get currentStatus => _currentStatus;
  InsoleEndpoint? get lastEndpoint => _targetEndpoint;

  Future<InsoleEndpoint?> loadSavedEndpoint() async {
    final SharedPreferences? p = _prefs;
    if (p == null) return null;
    final String? raw = p.getString(_lastEndpointKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final Map<String, dynamic> map = jsonDecode(raw) as Map<String, dynamic>;
      final InsoleEndpoint ep = InsoleEndpoint.fromJson(map);
      _targetEndpoint = ep;
      return ep;
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveEndpoint(InsoleEndpoint endpoint) async {
    await _prefs?.setString(_lastEndpointKey, jsonEncode(endpoint.toJson()));
  }

  Future<void> connect(InsoleEndpoint endpoint) async {
    _manualDisconnect = false;
    _reconnectTimer?.cancel();
    _reconnectAttempt = 0;
    _targetEndpoint = endpoint;
    await _saveEndpoint(endpoint);
    await _connectInternal(endpoint);
  }

  Future<void> _connectInternal(InsoleEndpoint endpoint) async {
    await _teardownTransport();

    final InsoleTransport transport = _transportFactory(endpoint.kind);
    _activeTransport = transport;

    _readingsSub = transport.readings.listen(_readingsCtrl.add);
    _statusSub = transport.status.listen((LinkStatus s) {
      _currentStatus = s;
      _statusCtrl.add(s);

      if (s.state == LinkState.connected) {
        _reconnectAttempt = 0;
      } else if (!_manualDisconnect &&
          (s.state == LinkState.disconnected || s.state == LinkState.error)) {
        _scheduleReconnect(reason: s.message);
      }
    });

    try {
      await transport.connect(endpoint);
    } catch (e) {
      if (!_manualDisconnect) {
        _scheduleReconnect(reason: e.toString());
      }
    }
  }

  void _scheduleReconnect({String? reason}) {
    if (_manualDisconnect || _targetEndpoint == null) return;
    if (_reconnectTimer?.isActive ?? false) return;

    final int delayMs = math.min(
      InsoleConstants.reconnectMaxBackoffMs,
      InsoleConstants.reconnectMinBackoffMs *
          math.pow(2, _reconnectAttempt).toInt(),
    );
    _reconnectAttempt++;

    final String detail = (reason != null && reason.isNotEmpty)
        ? ' ($reason)'
        : '';
    _currentStatus = LinkStatus(
      state: LinkState.reconnecting,
      kind: _targetEndpoint!.kind,
      deviceId: _targetEndpoint!.id,
      deviceName: _targetEndpoint!.name,
      message:
          'Reconnecting in ${(delayMs / 1000).toStringAsFixed(0)} s...$detail',
    );
    _statusCtrl.add(_currentStatus);

    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () {
      final InsoleEndpoint? ep = _targetEndpoint;
      if (ep != null && !_manualDisconnect) {
        _connectInternal(ep);
      }
    });
  }

  Future<void> sendCommand(InsoleCommand command) async {
    await _activeTransport?.sendCommand(command);
  }

  Future<void> disconnect() async {
    _manualDisconnect = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    await _teardownTransport();
    _currentStatus = const LinkStatus(state: LinkState.disconnected);
    _statusCtrl.add(_currentStatus);
  }

  Future<void> _teardownTransport() async {
    await _statusSub?.cancel();
    _statusSub = null;
    await _readingsSub?.cancel();
    _readingsSub = null;
    await _activeTransport?.dispose();
    _activeTransport = null;
  }

  Future<void> dispose() async {
    await disconnect();
    await _readingsCtrl.close();
    await _statusCtrl.close();
  }
}
