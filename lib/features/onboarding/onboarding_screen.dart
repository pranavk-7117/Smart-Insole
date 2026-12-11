import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _accepted = false;
  String? _permStatus;

  Future<void> _requestPermissions() async {
    final List<Permission> perms = <Permission>[
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.notification,
      if (Platform.isAndroid) Permission.locationWhenInUse,
    ];
    final Map<Permission, PermissionStatus> results = await perms.request();
    final bool anyDenied = results.values.any(
      (PermissionStatus s) => s.isDenied || s.isPermanentlyDenied,
    );
    setState(() {
      _permStatus = anyDenied
          ? 'Some permissions were denied. You can still use Wi-Fi or grant them in system settings.'
          : 'Permissions granted.';
    });
  }

  Future<void> _finish({required String route}) async {
    final AppSettingsState cur = ref.read(settingsProvider);
    await ref
        .read(settingsProvider.notifier)
        .update(
          cur.copyWith(disclaimerAccepted: true, onboardingCompleted: true),
        );
    if (!mounted) return;
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            const SizedBox(height: 12),
            Icon(
              Icons.health_and_safety_outlined,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 14),
            Text(
              'Adaptive Smart Insole',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Preventive Foot-Load Monitoring',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            GlassCard(
              borderColor: AppColors.primaryTeal.withValues(alpha: 0.4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Important Non-Diagnostic Notice',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(InsoleConstants.preventiveDisclaimer),
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _accepted,
                    onChanged: (bool? v) =>
                        setState(() => _accepted = v ?? false),
                    title: const Text(
                      'I understand this is a preventive decision-support tool, not a medical device.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Device Permissions',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Bluetooth and Local Network permissions allow connecting to your ESP32 insole. Notifications alert you when offloading is recommended.',
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _requestPermissions,
                    icon: const Icon(Icons.security),
                    label: const Text('Grant Permissions'),
                  ),
                  if (_permStatus != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(_permStatus!, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _accepted
                  ? () => _finish(route: '/more/device')
                  : null,
              icon: const Icon(Icons.bluetooth_connected),
              label: const Text('Connect ESP32 & Calibrate'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _accepted ? () => _finish(route: '/live') : null,
              child: const Text('Continue to Dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}
