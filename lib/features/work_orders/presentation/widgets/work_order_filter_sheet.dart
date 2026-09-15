import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_filter_controller.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_filter_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showWorkOrderFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => const _WorkOrderFilterSheet(),
  );
}

class _WorkOrderFilterSheet extends ConsumerWidget {
  const _WorkOrderFilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final WorkOrderFilterState filter = ref.watch(workOrderFilterControllerProvider);
    final WorkOrderFilterController controller = ref.read(workOrderFilterControllerProvider.notifier);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('Filters & sorting', style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              TextButton(onPressed: controller.clearFilters, child: const Text('Clear all')),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Status', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final status in WorkOrderStatus.values)
                FilterChip(
                  label: Text(status.name),
                  selected: filter.statuses.contains(status),
                  onSelected: (_) => controller.toggleStatus(status),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Priority', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final priority in WorkOrderPriority.values)
                FilterChip(
                  label: Text(priority.name),
                  selected: filter.priorities.contains(priority),
                  onSelected: (_) => controller.togglePriority(priority),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Sort by', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          SegmentedButton<WorkOrderSortMode>(
            segments: const [
              ButtonSegment(value: WorkOrderSortMode.schedule, label: Text('Schedule')),
              ButtonSegment(value: WorkOrderSortMode.urgency, label: Text('Urgency')),
              ButtonSegment(value: WorkOrderSortMode.distance, label: Text('Distance')),
            ],
            selected: {filter.sortMode},
            onSelectionChanged: (selection) => controller.setSortMode(selection.first),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Apply')),
        ],
      ),
    );
  }
}
