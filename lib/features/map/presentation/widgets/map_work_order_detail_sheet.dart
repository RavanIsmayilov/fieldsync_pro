import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/widgets/priority_badge.dart';
import 'package:fieldsync_pro/core/widgets/status_badge.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MapWorkOrderDetailSheet extends StatelessWidget {
  const MapWorkOrderDetailSheet({required this.workOrder, required this.onOpenDetail, super.key});

  final WorkOrder workOrder;
  final VoidCallback onOpenDetail;

  Future<void> _navigate() async {
    if (workOrder.latitude == null || workOrder.longitude == null) {
      return;
    }
    final Uri uri = Uri.parse(
      'https://www.openstreetmap.org/directions?to=${workOrder.latitude},${workOrder.longitude}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(workOrder.referenceNumber, style: Theme.of(context).textTheme.labelMedium),
          Text(workOrder.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(workOrder.siteAddress, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            children: [PriorityBadge(priority: workOrder.priority), StatusBadge(status: workOrder.status)],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _navigate,
                  icon: const Icon(Icons.directions_outlined),
                  label: const Text('Navigate'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onOpenDetail,
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Open'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
