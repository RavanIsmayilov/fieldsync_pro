import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:collection/collection.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/utilities/date_formatting.dart';
import 'package:fieldsync_pro/core/widgets/error_state.dart';
import 'package:fieldsync_pro/features/sync_center/application/sync_center_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConflictResolutionScreen extends ConsumerWidget {
  const ConflictResolutionScreen({required this.conflictId, super.key});

  final String conflictId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final database = ref.watch(appDatabaseProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Resolve conflict')),
      body: StreamBuilder<List<ConflictRecordEntity>>(
        stream: database.conflictDao.watchUnresolved(),
        builder: (context, snapshot) {
          final ConflictRecordEntity? conflict = snapshot.data?.firstWhereOrNull((c) => c.id == conflictId);
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (conflict == null) {
            return const ErrorState(message: 'This conflict has already been resolved.');
          }
          return _ConflictBody(conflict: conflict);
        },
      ),
    );
  }
}

class _ConflictBody extends ConsumerWidget {
  const _ConflictBody({required this.conflict});

  final ConflictRecordEntity conflict;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.amberWarning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_outlined, color: AppColors.amberDark),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'The field "${conflict.fieldName}" was changed both locally and by the dispatcher. Choose which version to keep.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Detected ${DateFormatting.relative(conflict.detectedAt, 'en')}', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.md),
          _ValueOption(
            title: 'Keep my version (local)',
            value: conflict.localValue,
            color: AppColors.bluePrimary,
            onSelect: () => _resolve(context, ref, useLocalValue: true),
          ),
          const SizedBox(height: AppSpacing.md),
          _ValueOption(
            title: 'Keep dispatcher version (server)',
            value: conflict.serverValue,
            color: AppColors.emeraldSuccess,
            onSelect: () => _resolve(context, ref, useLocalValue: false),
          ),
        ],
      ),
    );
  }

  Future<void> _resolve(BuildContext context, WidgetRef ref, {required bool useLocalValue}) async {
    await ref.read(syncCenterControllerProvider).resolveConflict(conflict, useLocalValue);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }
}

class _ValueOption extends StatelessWidget {
  const _ValueOption({required this.title, required this.value, required this.color, required this.onSelect});

  final String title;
  final String value;
  final Color color;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color)),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(onPressed: onSelect, child: const Text('Use this version')),
          ),
        ],
      ),
    );
  }
}
