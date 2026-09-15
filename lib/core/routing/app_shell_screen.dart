import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/core/widgets/app_shell.dart';
import 'package:fieldsync_pro/core/widgets/app_shell_destination.dart';
import 'package:fieldsync_pro/core/widgets/offline_banner.dart';
import 'package:fieldsync_pro/features/sync_center/application/sync_center_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const List<AppShellDestination> appShellDestinations = [
  AppShellDestination(label: 'Dashboard', icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard, path: '/dashboard'),
  AppShellDestination(label: 'Work Orders', icon: Icons.assignment_outlined, selectedIcon: Icons.assignment, path: '/work-orders'),
  AppShellDestination(label: 'Map', icon: Icons.map_outlined, selectedIcon: Icons.map, path: '/map'),
  AppShellDestination(label: 'Sync', icon: Icons.sync_outlined, selectedIcon: Icons.sync, path: '/sync-center'),
  AppShellDestination(label: 'Profile', icon: Icons.person_outline, selectedIcon: Icons.person, path: '/profile'),
];

class AppShellScreen extends ConsumerWidget {
  const AppShellScreen({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isOnline = ref.watch(connectivityStatusProvider).valueOrNull ?? true;
    final int pendingCount = ref.watch(pendingOperationsProvider).valueOrNull?.length ?? 0;

    return AppShell(
      destinations: appShellDestinations,
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) => navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
      banner: isOnline ? null : OfflineBanner(pendingCount: pendingCount),
      child: navigationShell,
    );
  }
}
