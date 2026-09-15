import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/core/sync/sync_engine.dart';
import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/utilities/date_formatting.dart';
import 'package:fieldsync_pro/core/widgets/empty_state.dart';
import 'package:fieldsync_pro/core/widgets/section_header.dart';
import 'package:fieldsync_pro/features/sync_center/application/sync_center_controller.dart';
import 'package:fieldsync_pro/features/sync_center/application/sync_center_providers.dart';
import 'package:fieldsync_pro/features/sync_center/presentation/widgets/sync_summary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SyncCenterScreen extends ConsumerWidget {
  const SyncCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isOnline = ref.watch(connectivityStatusProvider).valueOrNull ?? false;
    final List<SyncQueueEntry> pending = ref.watch(pendingOperationsProvider).valueOrNull ?? const [];
    final List<SyncQueueEntry> failed = ref.watch(failedOperationsProvider).valueOrNull ?? const [];
    final List<ConflictRecordEntity> conflicts = ref.watch(unresolvedConflictsProvider).valueOrNull ?? const [];
    final DateTime? lastSynced = ref.watch(lastSyncTimestampProvider);
    final SyncProgress progress = ref.watch(syncProgressProvider).valueOrNull ?? SyncProgress.idle;

    final bool isSyncing = progress.state == SyncRunState.running;

    return Scaffold(
      appBar: AppBar(title: const Text('Sync Center')),
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncCenterControllerProvider).runManualSync(),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            SyncSummaryCard(
              isOnline: isOnline,
              pendingCount: pending.length,
              failedCount: failed.length,
              conflictCount: conflicts.length,
              lastSyncedLabel: lastSynced != null ? DateFormatting.relative(lastSynced, 'en') : 'Never',
            ),
            const SizedBox(height: AppSpacing.md),
            if (isSyncing)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(
                      value: progress.total > 0 ? progress.completed / progress.total : null,
                    ),
                    const SizedBox(height: 4),
                    Text('Syncing ${progress.completed}/${progress.total}...', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              )
            else
              FilledButton.icon(
                onPressed: isOnline
                    ? () => ref.read(syncCenterControllerProvider).runManualSync()
                    : null,
                icon: const Icon(Icons.sync),
                label: Text(isOnline ? 'Sync now' : 'Offline - cannot sync'),
              ),
            const SizedBox(height: AppSpacing.lg),
            if (conflicts.isNotEmpty) ...[
              SectionHeader(title: 'Conflicts', subtitle: '${conflicts.length} need your attention'),
              for (final conflict in conflicts)
                Card(
                  color: AppColors.amberWarning.withValues(alpha: 0.08),
                  child: ListTile(
                    leading: const Icon(Icons.warning_amber_outlined, color: AppColors.amberDark),
                    title: Text(conflict.fieldName),
                    subtitle: Text('Local: ${conflict.localValue}  ·  Server: ${conflict.serverValue}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/sync-center/conflicts/${conflict.id}'),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
            ],
            if (failed.isNotEmpty) ...[
              const SectionHeader(title: 'Failed operations'),
              for (final entry in failed)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.error_outline, color: AppColors.syncFailed),
                    title: Text('${entry.operation.name} ${entry.entityType.name}'),
                    subtitle: Text(entry.lastError ?? 'Unknown error', maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          tooltip: 'Retry',
                          onPressed: () => ref.read(syncCenterControllerProvider).retryOperation(entry.id),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Discard',
                          onPressed: () => _confirmDiscard(context, ref, entry.id),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
            ],
            const SectionHeader(title: 'Pending operations'),
            if (pending.isEmpty)
              const EmptyState(
                icon: Icons.cloud_done_outlined,
                title: 'All caught up',
                message: 'Every change has been synchronized.',
              )
            else
              for (final entry in pending)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.cloud_upload_outlined, color: AppColors.syncPending),
                    title: Text('${entry.operation.name} ${entry.entityType.name}'),
                    subtitle: Text('Queued ${DateFormatting.relative(entry.createdAt, 'en')}'),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDiscard(BuildContext context, WidgetRef ref, String entryId) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard operation'),
        content: const Text('This change will be permanently discarded and will not be synced.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Keep')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Discard')),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(syncCenterControllerProvider).discardOperation(entryId);
    }
  }
}
