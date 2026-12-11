import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/glass_card.dart';
import '../../domain/models/pipeline_config.dart';
import '../../domain/models/zone.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettingsState s = ref.watch(settingsProvider);
    final PipelineConfig cfg = s.config;
    final SettingsNotifier notifier = ref.read(settingsProvider.notifier);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'General & Appearance',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<ThemeMode>(
                  initialValue: s.themeMode,
                  decoration: const InputDecoration(labelText: 'Theme'),
                  items: const <DropdownMenuItem<ThemeMode>>[
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('System'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text('Light'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text('Dark'),
                    ),
                  ],
                  onChanged: (ThemeMode? m) {
                    if (m != null) notifier.update(s.copyWith(themeMode: m));
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Left Foot Mode'),
                  subtitle: const Text('Mirrors heatmap & COP coordinates'),
                  value: cfg.isLeftFoot,
                  onChanged: (bool v) => notifier.update(
                    s.copyWith(config: cfg.copyWith(isLeftFoot: v)),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use Fahrenheit (°F)'),
                  value: s.useFahrenheit,
                  onChanged: (bool v) =>
                      notifier.update(s.copyWith(useFahrenheit: v)),
                ),
                DropdownButtonFormField<String>(
                  initialValue: s.preferredTransport,
                  decoration: const InputDecoration(
                    labelText: 'Default Transport',
                  ),
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem(value: 'ble', child: Text('BLE GATT')),
                    DropdownMenuItem(
                      value: 'wifi',
                      child: Text('Wi-Fi WebSocket'),
                    ),
                  ],
                  onChanged: (String? v) {
                    if (v != null) {
                      notifier.update(s.copyWith(preferredTransport: v));
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Notifications & Quiet Hours
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Notifications & Alerts',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Local Notifications'),
                  value: s.notificationsEnabled,
                  onChanged: (bool v) =>
                      notifier.update(s.copyWith(notificationsEnabled: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Quiet Hours (22:00 – 07:00)'),
                  value: s.quietHoursEnabled,
                  onChanged: (bool v) =>
                      notifier.update(s.copyWith(quietHoursEnabled: v)),
                ),
                _IntStepper(
                  label: 'Escalate Hysteresis N (ticks)',
                  value: cfg.alertEscalateN,
                  min: 1,
                  max: 15,
                  onChanged: (int v) => notifier.update(
                    s.copyWith(config: cfg.copyWith(alertEscalateN: v)),
                  ),
                ),
                _IntStepper(
                  label: 'Recover Hysteresis M (ticks)',
                  value: cfg.alertRecoverM,
                  min: 1,
                  max: 20,
                  onChanged: (int v) => notifier.update(
                    s.copyWith(config: cfg.copyWith(alertRecoverM: v)),
                  ),
                ),
                _IntStepper(
                  label: 'Level-2 Haptic Repeat (min)',
                  value: cfg.level2HapticRepeatMinutes,
                  min: 1,
                  max: 30,
                  onChanged: (int v) => notifier.update(
                    s.copyWith(
                      config: cfg.copyWith(level2HapticRepeatMinutes: v),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Advanced Constants + Read-only Zone Weights
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Advanced Formula Constants',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton(
                      onPressed: () => notifier.update(
                        s.copyWith(config: const PipelineConfig()),
                      ),
                      child: const Text('Reset Defaults'),
                    ),
                  ],
                ),
                _DoubleSlider(
                  label: 'Metric Response Time τ_ū (s)',
                  value: cfg.uBarTauSeconds,
                  min: 2,
                  max: 20,
                  onChanged: (double v) => notifier.update(
                    s.copyWith(config: cfg.copyWith(uBarTauSeconds: v)),
                  ),
                ),
                _DoubleSlider(
                  label: 'Stress Budget E0 (WEU)',
                  value: cfg.e0,
                  min: 10,
                  max: 60,
                  onChanged: (double v) =>
                      notifier.update(s.copyWith(config: cfg.copyWith(e0: v))),
                ),
                _DoubleSlider(
                  label: 'ARM Gain k_a',
                  value: cfg.kA,
                  min: 0.02,
                  max: 0.25,
                  decimals: 2,
                  onChanged: (double v) =>
                      notifier.update(s.copyWith(config: cfg.copyWith(kA: v))),
                ),
                _DoubleSlider(
                  label: 'Recovery Decay τ_rec (s)',
                  value: cfg.tauRecSeconds,
                  min: 120,
                  max: 1200,
                  onChanged: (double v) => notifier.update(
                    s.copyWith(config: cfg.copyWith(tauRecSeconds: v)),
                  ),
                ),
                const Divider(),
                Text(
                  'Zone Weights (Read-Only Defaults)',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  children: ZoneId.values
                      .map((ZoneId z) => Text('${z.code}: ${z.defaultWeight}'))
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Data & Calibration management
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Data & Calibration',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    await ref.read(calibrationProvider.notifier).reset();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Calibration reset.')),
                    );
                  },
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reset Calibration'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: () async {
                    await ref.read(appDatabaseProvider).deleteAllData();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('All local sessions and alerts deleted.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.delete_forever),
                  label: const Text('Delete All On-Device Data'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Non-diagnostic disclaimer
          const GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Preventive Non-Diagnostic Disclaimer',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 6),
                Text(
                  InsoleConstants.preventiveDisclaimer,
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IntStepper extends StatelessWidget {
  const _IntStepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(label)),
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: value > min ? () => onChanged(value - 1) : null,
        ),
        Text('$value', style: const TextStyle(fontWeight: FontWeight.w700)),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }
}

class _DoubleSlider extends StatelessWidget {
  const _DoubleSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.decimals = 0,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(label),
            Text(
              value.toStringAsFixed(decimals),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
