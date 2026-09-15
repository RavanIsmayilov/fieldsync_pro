import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({required this.priority, super.key, this.compact = false});

  final WorkOrderPriority priority;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon, String label) = switch (priority) {
      WorkOrderPriority.low => (AppColors.priorityLow, Icons.south_outlined, 'Low'),
      WorkOrderPriority.normal => (AppColors.priorityNormal, Icons.remove, 'Normal'),
      WorkOrderPriority.high => (AppColors.priorityHigh, Icons.north_outlined, 'High'),
      WorkOrderPriority.urgent => (AppColors.priorityUrgent, Icons.priority_high, 'Urgent'),
    };

    return Semantics(
      label: '$label priority',
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? AppSpacing.xs : AppSpacing.sm, vertical: AppSpacing.xs / 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
