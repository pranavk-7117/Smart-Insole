import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/app_providers.dart';
import '../../core/widgets/glass_card.dart';
import '../../domain/models/calibration_profile.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  Future<void> _confirmApplyDefaults(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Apply Default Calibration?'),
        content: const Text(
          'This sets your insole baselines to the tested 1 kΩ preset values '
          '(Big Toe 55%, Medial 87%, Lateral 89%, Midfoot 50%, Heel 91%) '
          'with zero resting offset. Use this anytime if calibration feels off.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Apply Defaults'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final bool isLeft = ref.read(settingsProvider).config.isLeftFoot;
    await ref
        .read(calibrationProvider.notifier)
        .save(CalibrationProfile.hardwarePreset(isLeftFoot: isLeft));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Default calibration values applied.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          _MoreTile(
            icon: Icons.bluetooth_connected,
            title: 'Device & Connectivity',
            subtitle: 'BLE scan, Wi-Fi mDNS/SoftAP, link health, test haptic',
            onTap: () => context.go('/more/device'),
          ),
          const SizedBox(height: 10),
          _MoreTile(
            icon: Icons.history,
            title: 'History & Replay',
            subtitle: 'Past sessions, CSV/PDF export, CSV replay import',
            onTap: () => context.go('/more/history'),
          ),
          const SizedBox(height: 10),
          _MoreTile(
            icon: Icons.tune,
            title: 'Calibration Wizard',
            subtitle: '2-step zero & standing baseline calibration',
            onTap: () => context.go('/more/calibration'),
          ),
          const SizedBox(height: 10),
          _MoreTile(
            icon: Icons.restore,
            title: 'Use Default Calibration Values',
            subtitle: 'Switch to tested preset baselines if calibration feels inaccurate',
            onTap: () => _confirmApplyDefaults(context, ref),
          ),
          const SizedBox(height: 10),
          _MoreTile(
            icon: Icons.account_tree_outlined,
            title: 'How It Works',
            subtitle: 'System flowcharts and plain-language metric glossary',
            onTap: () => context.go('/more/how-it-works'),
          ),
          const SizedBox(height: 10),
          _MoreTile(
            icon: Icons.settings_outlined,
            title: 'Settings',
            subtitle: 'Thresholds, constants, quiet hours, theme, disclaimer',
            onTap: () => context.go('/more/settings'),
          ),
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, size: 28),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
