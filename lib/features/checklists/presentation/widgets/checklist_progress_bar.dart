import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/features/checklists/domain/entities/checklist_item.dart';
import 'package:flutter/material.dart';

class ChecklistProgressBar extends StatelessWidget {
  const ChecklistProgressBar({required this.items, super.key});

  final List<ChecklistItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    final int completed = items.where((i) => i.completed).length;
    final double progress = completed / items.length;
    final int requiredIncomplete = items.where((i) => i.required && !i.completed).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  color: progress == 1 ? AppColors.emeraldSuccess : AppColors.bluePrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text('$completed/${items.length}', style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
        if (requiredIncomplete > 0) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            '$requiredIncomplete required item(s) remaining',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.amberDark),
          ),
        ],
      ],
    );
  }
}
