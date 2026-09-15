import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/widgets/status_badge.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:flutter/material.dart';

class ActiveWorkOrderBanner extends StatelessWidget {
  const ActiveWorkOrderBanner({required this.workOrder, required this.onTap, super.key});

  final WorkOrder workOrder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bluePrimary,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.bolt, color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                  Text('CURRENT JOB', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white70)),
                  const Spacer(),
                  StatusBadge(status: workOrder.status),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                workOrder.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(workOrder.siteAddress, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Open', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.white)),
                    const Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
