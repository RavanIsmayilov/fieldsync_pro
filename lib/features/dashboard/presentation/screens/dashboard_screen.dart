import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/utilities/date_formatting.dart';
import 'package:fieldsync_pro/core/widgets/priority_badge.dart';
import 'package:fieldsync_pro/core/widgets/section_header.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_controller.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_providers.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_state.dart';
import 'package:fieldsync_pro/features/dashboard/application/dashboard_providers.dart';
import 'package:fieldsync_pro/features/dashboard/presentation/widgets/active_work_order_banner.dart';
import 'package:fieldsync_pro/features/dashboard/presentation/widgets/completion_stats_card.dart';
import 'package:fieldsync_pro/features/sync_center/application/sync_center_controller.dart';
import 'package:fieldsync_pro/features/sync_center/application/sync_center_providers.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AuthState authState = ref.watch(authControllerProvider);
    final DashboardSummary summary = ref.watch(dashboardSummaryProvider);
    final bool isOnline = ref.watch(connectivityStatusProvider).valueOrNull ?? false;
    final int pendingCount = ref.watch(pendingOperationsProvider).valueOrNull?.length ?? 0;

    final String technicianName = authState is AuthAuthenticated ? authState.technician.fullName.split(' ').first : 'there';

    return Scaffold(
      appBar: AppBar(
        title: Text(_greeting(technicianName)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notifications',
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncCenterControllerProvider).runManualSync(),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            if (!isOnline)
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.amberWarning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.cloud_off_outlined, color: AppColors.amberDark, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text('Working offline · $pendingCount change(s) pending sync')),
                    TextButton(onPressed: () => context.push('/sync-center'), child: const Text('View')),
                  ],
                ),
              ),
            if (summary.activeWorkOrder != null) ...[
              ActiveWorkOrderBanner(
                workOrder: summary.activeWorkOrder!,
                onTap: () => context.push('/work-orders/${summary.activeWorkOrder!.id}'),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            CompletionStatsCard(completed: summary.completedToday, total: summary.totalToday),
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(title: 'Quick actions'),
            _QuickActionsRow(pendingCount: pendingCount),
            if (summary.urgentWorkOrders.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(
                title: 'Urgent',
                trailing: TextButton(onPressed: () => context.go('/work-orders'), child: const Text('See all')),
              ),
              for (final workOrder in summary.urgentWorkOrders.take(3))
                _CompactWorkOrderRow(workOrder: workOrder, onTap: () => context.push('/work-orders/${workOrder.id}')),
            ],
            if (summary.upcoming.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: 'Upcoming'),
              for (final workOrder in summary.upcoming)
                _CompactWorkOrderRow(workOrder: workOrder, onTap: () => context.push('/work-orders/${workOrder.id}')),
            ],
          ],
        ),
      ),
    );
  }

  String _greeting(String name) {
    final int hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning, $name';
    }
    if (hour < 18) {
      return 'Good afternoon, $name';
    }
    return 'Good evening, $name';
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({required this.pendingCount});

  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 88,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _QuickActionButton(icon: Icons.assignment_outlined, label: 'Work orders', onTap: () => context.go('/work-orders')),
          _QuickActionButton(icon: Icons.map_outlined, label: 'Map', onTap: () => context.go('/map')),
          _QuickActionButton(
            icon: Icons.sync,
            label: 'Sync ($pendingCount)',
            onTap: () => context.push('/sync-center'),
          ),
          _QuickActionButton(icon: Icons.people_outline, label: 'Customers', onTap: () => context.push('/customers')),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: Material(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Container(
            width: 92,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: scheme.primary),
                const SizedBox(height: 4),
                Text(label, style: Theme.of(context).textTheme.labelSmall, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactWorkOrderRow extends StatelessWidget {
  const _CompactWorkOrderRow({required this.workOrder, required this.onTap});

  final WorkOrder workOrder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        onTap: onTap,
        title: Text(workOrder.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(DateFormatting.dateTime(workOrder.scheduledStart, 'en')),
        trailing: PriorityBadge(priority: workOrder.priority, compact: true),
      ),
    );
  }
}
