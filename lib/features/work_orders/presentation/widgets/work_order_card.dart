import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/utilities/date_formatting.dart';
import 'package:fieldsync_pro/core/widgets/priority_badge.dart';
import 'package:fieldsync_pro/core/widgets/status_badge.dart';
import 'package:fieldsync_pro/core/widgets/sync_badge.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:flutter/material.dart';

class WorkOrderCard extends StatelessWidget {
  const WorkOrderCard({required this.workOrder, super.key, this.onTap});

  final WorkOrder workOrder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String locale = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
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
                  Expanded(
                    child: Text(
                      workOrder.referenceNumber,
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(color: scheme.onSurface.withValues(alpha: 0.55)),
                    ),
                  ),
                  SyncBadge(status: workOrder.syncStatus),
                ],
              ),
              const SizedBox(height: 4),
              Text(workOrder.title, style: Theme.of(context).textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 16, color: scheme.onSurface.withValues(alpha: 0.55)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      workOrder.siteAddress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurface.withValues(alpha: 0.65)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.schedule_outlined, size: 16, color: scheme.onSurface.withValues(alpha: 0.55)),
                  const SizedBox(width: 4),
                  Text(
                    DateFormatting.weekdayDate(workOrder.scheduledStart, locale),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurface.withValues(alpha: 0.65)),
                  ),
                  const Text(' · '),
                  Text(
                    DateFormatting.time(workOrder.scheduledStart, locale),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurface.withValues(alpha: 0.65)),
                  ),
                  if (workOrder.isOverdue) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.warning_amber_rounded, size: 14, color: Theme.of(context).colorScheme.error),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  PriorityBadge(priority: workOrder.priority),
                  StatusBadge(status: workOrder.status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
