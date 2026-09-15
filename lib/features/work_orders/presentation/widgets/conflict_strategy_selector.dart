import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_providers.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConflictStrategySelector extends ConsumerWidget {
  const ConflictStrategySelector({required this.workOrder, super.key});

  final WorkOrder workOrder;

  String _label(ConflictFieldStrategy? strategy) => switch (strategy) {
        null => 'Use default (recommended)',
        ConflictFieldStrategy.serverWins => 'Dispatcher wins',
        ConflictFieldStrategy.localWins => 'My changes win',
        ConflictFieldStrategy.manualMerge => 'Always ask me',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Conflict resolution for this work order', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            'Choose how conflicting changes should be resolved when both you and the dispatcher edit the same field.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<ConflictFieldStrategy?>(
            initialValue: workOrder.conflictStrategyOverride,
            isExpanded: true,
            items: [
              DropdownMenuItem(value: null, child: Text(_label(null))),
              for (final strategy in ConflictFieldStrategy.values)
                DropdownMenuItem(value: strategy, child: Text(_label(strategy))),
            ],
            onChanged: (value) => ref.read(workOrderRepositoryProvider).setConflictStrategyOverride(workOrder.id, value),
          ),
        ],
      ),
    );
  }
}
