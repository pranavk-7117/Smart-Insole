import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/glass_card.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
            subtitle: '3-step zero, standing, and walking baseline calibration',
            onTap: () => context.go('/more/calibration'),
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
