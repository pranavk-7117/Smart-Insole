import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/alerts/alerts_screen.dart';
import '../../features/analysis/analysis_screen.dart';
import '../../features/calibration/calibration_screen.dart';
import '../../features/device/device_screen.dart';
import '../../features/history/history_screen.dart';
import '../../features/how_it_works/how_it_works_screen.dart';
import '../../features/live/live_dashboard_screen.dart';
import '../../features/more/more_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/zones/zone_detail_screen.dart';
import '../../features/zones/zones_screen.dart';
import '../providers/app_providers.dart';

final appRouterProvider = Provider<GoRouter>((Ref ref) {
  final bool onboarded = ref.read(settingsProvider).onboardingCompleted;

  return GoRouter(
    initialLocation: onboarded ? '/live' : '/onboarding',
    routes: <RouteBase>[
      GoRoute(
        path: '/onboarding',
        builder: (BuildContext context, GoRouterState state) =>
            const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) {
              return _AppShellScaffold(navigationShell: navigationShell);
            },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/live',
                builder: (_, _) => const LiveDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/zones',
                builder: (_, _) => const ZonesScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: ':zoneIdx',
                    builder: (_, GoRouterState state) {
                      final int idx =
                          int.tryParse(
                            state.pathParameters['zoneIdx'] ?? '0',
                          ) ??
                          0;
                      return ZoneDetailScreen(zoneIndex: idx);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/analysis',
                builder: (_, _) => const AnalysisScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: '/alerts', builder: (_, _) => const AlertsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/more',
                builder: (_, _) => const MoreScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'device',
                    builder: (_, _) => const DeviceScreen(),
                  ),
                  GoRoute(
                    path: 'history',
                    builder: (_, _) => const HistoryScreen(),
                  ),
                  GoRoute(
                    path: 'calibration',
                    builder: (_, _) => const CalibrationScreen(),
                  ),
                  GoRoute(
                    path: 'how-it-works',
                    builder: (_, _) => const HowItWorksScreen(),
                  ),
                  GoRoute(
                    path: 'settings',
                    builder: (_, _) => const SettingsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _AppShellScaffold extends ConsumerWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int unackCount = ref.watch(
      liveSessionProvider.select(
        (LiveSessionState s) =>
            s.activeAlerts.where((a) => !a.acknowledged).length,
      ),
    );

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (int index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: <NavigationDestination>[
          const NavigationDestination(
            icon: Icon(Icons.monitor_heart_outlined),
            selectedIcon: Icon(Icons.monitor_heart),
            label: 'Live',
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Zones',
          ),
          const NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Analysis',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: unackCount > 0,
              label: Text('$unackCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: unackCount > 0,
              label: Text('$unackCount'),
              child: const Icon(Icons.notifications),
            ),
            label: 'Alerts',
          ),
          const NavigationDestination(
            icon: Icon(Icons.menu),
            selectedIcon: Icon(Icons.menu_open),
            label: 'More',
          ),
        ],
      ),
    );
  }
}
