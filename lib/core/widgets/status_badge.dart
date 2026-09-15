import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  final WorkOrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon, String label) = switch (status) {
      WorkOrderStatus.assigned => (AppColors.statusAssigned, Icons.assignment_outlined, 'Assigned'),
      WorkOrderStatus.travelling => (AppColors.statusTravelling, Icons.directions_car_outlined, 'Travelling'),
      WorkOrderStatus.arrived => (AppColors.statusArrived, Icons.location_on_outlined, 'Arrived'),
      WorkOrderStatus.inProgress => (AppColors.statusInProgress, Icons.build_outlined, 'In progress'),
      WorkOrderStatus.paused => (AppColors.statusPaused, Icons.pause_circle_outline, 'Paused'),
      WorkOrderStatus.completed => (AppColors.statusCompleted, Icons.check_circle_outline, 'Completed'),
      WorkOrderStatus.cancelled => (AppColors.statusCancelled, Icons.cancel_outlined, 'Cancelled'),
    };

    return Semantics(
      label: 'Status: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
