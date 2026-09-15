import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/features/checklists/application/checklist_providers.dart';
import 'package:fieldsync_pro/features/checklists/domain/entities/checklist_item.dart';
import 'package:fieldsync_pro/features/checklists/presentation/widgets/checklist_item_tile.dart';
import 'package:fieldsync_pro/features/checklists/presentation/widgets/checklist_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChecklistSection extends ConsumerWidget {
  const ChecklistSection({required this.workOrderId, super.key, this.onCapturePhoto});

  final String workOrderId;
  final ValueChanged<ChecklistItem>? onCapturePhoto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ChecklistItem>> checklistAsync = ref.watch(checklistForWorkOrderProvider(workOrderId));

    return checklistAsync.when(
      data: (items) {
        if (items.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Text('No checklist items for this work order.'),
          );
        }
        final List<ChecklistItem> sorted = [...items]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChecklistProgressBar(items: sorted),
            const SizedBox(height: AppSpacing.md),
            for (final item in sorted)
              ChecklistItemTile(item: item, onCapturePhoto: () => onCapturePhoto?.call(item)),
          ],
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Text('Could not load checklist: $error'),
    );
  }
}
