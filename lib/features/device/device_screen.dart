import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wifi_iot/wifi_iot.dart';

import '../../core/constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/transports/ble_insole_transport.dart';
import '../../data/transports/insole_transport.dart';
import '../../data/transports/wifi_insole_transport.dart';

class DeviceScreen extends ConsumerStatefulWidget {
  const DeviceScreen({super.key});

  @override
  ConsumerState<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends ConsumerState<DeviceScreen> {
  TransportKind _selectedKind = TransportKind.ble;
  bool _scanning = false;
  List<InsoleEndpoint> _discovered = <InsoleEndpoint>[];
  StreamSubscription<List<InsoleEndpoint>>? _bleScanSub;
  final TextEditingController _ipCtrl =
      TextEditingController(text: InsoleConstants.wifiSoftApIp);
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    final String pref = ref.read(settingsProvider).preferredTransport;
    _selectedKind = pref == 'wifi' ? TransportKind.wifi : TransportKind.ble;
  }

  @override
  void dispose() {
    _bleScanSub?.cancel();
    _ipCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanBle() async {
    final PermissionStatus scanPerm = await Permission.bluetoothScan.request();
    final PermissionStatus connPerm =
        await Permission.bluetoothConnect.request();
    await Permission.locationWhenInUse.request();
    if (scanPerm.isDenied ||
        scanPerm.isPermanentlyDenied ||
        connPerm.isDenied ||
        connPerm.isPermanentlyDenied) {
      setState(() {
        _statusMessage =
            'Bluetooth permission is required to find your insole. You can enable it in Settings or connect over Wi-Fi.';
      });
      return;
    }

    final BluetoothAdapterState adapterState =
        await FlutterBluePlus.adapterState.first;
    if (adapterState != BluetoothAdapterState.on) {
      setState(() {
        _statusMessage = 'Bluetooth is turned off. Please turn it on and try again.';
      });
      return;
    }

    await _bleScanSub?.cancel();
    setState(() {
      _scanning = true;
      _discovered = <InsoleEndpoint>[];
      _statusMessage = 'Searching for nearby SmartInsole...';
    });

    _bleScanSub = BleInsoleTransport.scanForDevices().listen(
      (List<InsoleEndpoint> eps) {
        if (!mounted) return;
        setState(() => _discovered = eps);
      },
      onDone: () {
        if (!mounted) return;
        setState(() {
          _scanning = false;
          if (_discovered.isEmpty) {
            _statusMessage =
                'No insole found nearby. Make sure it is powered on and within range.';
          } else {
            _statusMessage = 'Tap your insole below to connect.';
          }
        });
      },
      onError: (Object e) {
        if (!mounted) return;
        setState(() {
          _scanning = false;
          _statusMessage = 'Could not scan for Bluetooth devices: $e';
        });
      },
    );
  }

  Future<void> _discoverWifi() async {
    setState(() {
      _scanning = true;
      _discovered = <InsoleEndpoint>[];
      _statusMessage = 'Looking for SmartInsole on Wi-Fi...';
    });
    String? ssid;
    try {
      ssid = await WiFiForIoTPlugin.getSSID();
    } catch (_) {}
    final List<InsoleEndpoint> eps =
        await WifiInsoleTransport.discoverDevices();
    if (!mounted) return;
    setState(() {
      _scanning = false;
      _discovered = eps;
      final String netText =
          (ssid != null && ssid.isNotEmpty) ? 'Connected to "$ssid". ' : '';
      _statusMessage =
          '${netText}To connect directly, join "${InsoleConstants.wifiSoftApSsid}" in your phone\'s Wi-Fi settings, then tap below.';
    });
  }

  Future<void> _connectEndpoint(InsoleEndpoint ep) async {
    setState(() => _statusMessage = 'Connecting to ${ep.name}...');
    try {
      await ref.read(liveSessionProvider.notifier).connect(ep);
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = 'Unable to connect: $e');
    }
  }

  String _friendlyStatusLabel(LinkState s) {
    switch (s) {
      case LinkState.connected:
        return 'Connected';
      case LinkState.connecting:
        return 'Connecting';
      case LinkState.reconnecting:
        return 'Reconnecting';
      case LinkState.scanning:
        return 'Searching';
      case LinkState.error:
        return 'Attention';
      case LinkState.disconnected:
        return 'Not Connected';
    }
  }

  String _signalLabel(int? rssi) {
    if (rssi == null) return '';
    if (rssi >= -65) return 'Strong signal';
    if (rssi >= -80) return 'Good signal';
    return 'Weak signal';
  }

  @override
  Widget build(BuildContext context) {
    final LiveSessionState session = ref.watch(liveSessionProvider);
    final LinkStatus link = session.linkStatus;
    final InsoleEndpoint? lastEp =
        ref.read(liveSessionProvider.notifier).transportManager.lastEndpoint;
    final ThemeData theme = Theme.of(context);

    final double qualityPct = (100.0 - link.dropPct).clamp(0.0, 100.0);

    return Scaffold(
      appBar: AppBar(title: const Text('Connect Insole')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          // Connection Status Card
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      'Insole Status',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    StatusChip(
                      label: _friendlyStatusLabel(link.state),
                      color: link.isConnected
                          ? AppColors.riskLow
                          : link.state == LinkState.error
                              ? AppColors.riskHigh
                              : AppColors.riskModerate,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (link.isConnected)
                  Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    children: <Widget>[
                      Text(
                        'Stream: ${link.packetsPerSec.toStringAsFixed(1)} Hz',
                      ),
                      Text('Quality: ${qualityPct.toStringAsFixed(0)}%'),
                      if (link.rssi != null)
                        Text(_signalLabel(link.rssi)),
                      if (link.latencyMs != null)
                        Text('Response: ${link.latencyMs} ms'),
                    ],
                  )
                else
                  Text(
                    'Pair your SmartInsole via Bluetooth or Wi-Fi to start monitoring.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (link.message != null &&
                    link.message!.isNotEmpty &&
                    !link.isConnected) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    link.message!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: link.state == LinkState.error
                          ? AppColors.riskHigh
                          : AppColors.riskModerate,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: <Widget>[
                    FilledButton.tonalIcon(
                      onPressed: link.isConnected
                          ? () => ref
                              .read(liveSessionProvider.notifier)
                              .sendHaptic()
                          : null,
                      icon: const Icon(Icons.vibration),
                      label: const Text('Test Vibration'),
                    ),
                    if (link.isConnected)
                      OutlinedButton(
                        onPressed: () => ref
                            .read(liveSessionProvider.notifier)
                            .disconnect(),
                        child: const Text('Disconnect'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (lastEp != null && !link.isConnected) ...<Widget>[
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        lastEp.kind == TransportKind.ble
                            ? Icons.bluetooth
                            : Icons.wifi,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Last Used: ${lastEp.name}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              lastEp.kind == TransportKind.ble
                                  ? 'Bluetooth'
                                  : 'Wi-Fi (${lastEp.id})',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _connectEndpoint(lastEp),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Reconnect'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Clean Connection Method Picker
          SegmentedButton<TransportKind>(
            segments: const <ButtonSegment<TransportKind>>[
              ButtonSegment<TransportKind>(
                value: TransportKind.ble,
                icon: Icon(Icons.bluetooth),
                label: Text('Bluetooth'),
              ),
              ButtonSegment<TransportKind>(
                value: TransportKind.wifi,
                icon: Icon(Icons.wifi),
                label: Text('Wi-Fi'),
              ),
            ],
            selected: <TransportKind>{_selectedKind},
            onSelectionChanged: (Set<TransportKind> s) =>
                setState(() => _selectedKind = s.first),
          ),
          const SizedBox(height: 12),

          if (_selectedKind == TransportKind.ble) ...<Widget>[
            FilledButton.icon(
              onPressed: _scanning ? null : _scanBle,
              icon: const Icon(Icons.bluetooth_searching),
              label: Text(_scanning ? 'Searching...' : 'Find Insole via Bluetooth'),
            ),
          ] else ...<Widget>[
            FilledButton.icon(
              onPressed: _scanning ? null : _discoverWifi,
              icon: const Icon(Icons.wifi_find),
              label: Text(
                _scanning ? 'Searching...' : 'Find Insole on Wi-Fi',
              ),
            ),
            const SizedBox(height: 10),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text(
                  'Enter IP Address Manually',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: TextField(
                            controller: _ipCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Insole IP Address',
                              hintText: '192.168.4.1',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton(
                          onPressed: () => _connectEndpoint(
                            InsoleEndpoint(
                              kind: TransportKind.wifi,
                              id: _ipCtrl.text.trim(),
                              name: 'SmartInsole (${_ipCtrl.text.trim()})',
                              isSoftAp: _ipCtrl.text.trim() ==
                                  InsoleConstants.wifiSoftApIp,
                            ),
                          ),
                          child: const Text('Connect'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (_statusMessage != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              _statusMessage!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],

          const SizedBox(height: 12),
          ..._discovered.map(
            (InsoleEndpoint ep) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                onTap: () => _connectEndpoint(ep),
                child: Row(
                  children: <Widget>[
                    Icon(
                      ep.kind == TransportKind.ble
                          ? Icons.bluetooth
                          : Icons.wifi,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            ep.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            ep.kind == TransportKind.ble
                                ? _signalLabel(ep.rssi).isNotEmpty
                                    ? _signalLabel(ep.rssi)
                                    : 'Tap to connect'
                                : (ep.isSoftAp
                                    ? 'Direct Insole Hotspot (192.168.4.1)'
                                    : ep.id),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),
          const GlassCard(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                'Technical Details',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    '• Bluetooth Low Energy (GATT): ${InsoleConstants.bleDeviceName}\n'
                    '• Wi-Fi Direct Hotspot: ${InsoleConstants.wifiSoftApSsid} (${InsoleConstants.wifiSoftApIp})\n'
                    '• Local Network Host: ${InsoleConstants.wifiMdnsName}',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
