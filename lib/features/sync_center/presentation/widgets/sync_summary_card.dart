import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class SyncSummaryCard extends StatelessWidget {
  const SyncSummaryCard({
    required this.isOnline,
    required this.pendingCount,
    required this.failedCount,
    required this.conflictCount,
    required this.lastSyncedLabel,
    super.key,
  });

  final bool isOnline;
  final int pendingCount;
  final int failedCount;
  final int conflictCount;
  final String lastSyncedLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: scheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isOnline ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                color: isOnline ? AppColors.emeraldSuccess : AppColors.amberWarning,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                isOnline ? 'Online' : 'Offline',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              Text('Last sync: $lastSyncedLabel', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _StatTile(label: 'Pending', value: pendingCount, color: AppColors.syncPending),
              _StatTile(label: 'Failed', value: failedCount, color: AppColors.syncFailed),
              _StatTile(label: 'Conflicts', value: conflictCount, color: AppColors.syncConflict),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
