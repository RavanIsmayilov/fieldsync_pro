import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:flutter/material.dart';

class WorkOrderMapMarker extends StatelessWidget {
  const WorkOrderMapMarker({required this.workOrder, required this.isSelected, required this.onTap, super.key});

  final WorkOrder workOrder;
  final bool isSelected;
  final VoidCallback onTap;

  Color get _color => switch (workOrder.priority) {
        WorkOrderPriority.urgent => AppColors.priorityUrgent,
        WorkOrderPriority.high => AppColors.priorityHigh,
        WorkOrderPriority.normal => AppColors.priorityNormal,
        WorkOrderPriority.low => AppColors.priorityLow,
      };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: isSelected ? 3 : 2),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 6)],
            ),
            child: Icon(Icons.build, color: Colors.white, size: isSelected ? 20 : 16),
          ),
        ],
      ),
    );
  }
}
