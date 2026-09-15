import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/core/widgets/primary_action_panel.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_status_controller.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WorkOrderActionPanel extends ConsumerStatefulWidget {
  const WorkOrderActionPanel({required this.workOrder, super.key});

  final WorkOrder workOrder;

  @override
  ConsumerState<WorkOrderActionPanel> createState() => _WorkOrderActionPanelState();
}

class _WorkOrderActionPanelState extends ConsumerState<WorkOrderActionPanel> {
  bool _isSubmitting = false;

  Future<void> _transition(WorkOrderStatus status) async {
    setState(() => _isSubmitting = true);
    final Result<void> result = await ref.read(workOrderStatusControllerProvider).transition(widget.workOrder, status);
    if (!mounted) {
      return;
    }
    setState(() => _isSubmitting = false);
    result.fold((_) {}, (failure) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.userMessage)));
    });
  }

  Future<void> _confirmCancel() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel work order'),
        content: const Text('This action cannot be undone. Are you sure you want to cancel this work order?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Keep active')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Cancel work order')),
        ],
      ),
    );
    if (confirmed ?? false) {
      await _transition(WorkOrderStatus.cancelled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final WorkOrderStatus status = widget.workOrder.status;

    switch (status) {
      case WorkOrderStatus.assigned:
        return PrimaryActionPanel(
          label: 'Start travelling',
          icon: Icons.directions_car_outlined,
          isLoading: _isSubmitting,
          onPressed: () => _transition(WorkOrderStatus.travelling),
          secondaryLabel: 'Cancel',
          onSecondaryPressed: _confirmCancel,
        );
      case WorkOrderStatus.travelling:
        return PrimaryActionPanel(
          label: 'Mark arrived',
          icon: Icons.location_on_outlined,
          isLoading: _isSubmitting,
          onPressed: () => _transition(WorkOrderStatus.arrived),
          secondaryLabel: 'Pause',
          onSecondaryPressed: () => _transition(WorkOrderStatus.paused),
        );
      case WorkOrderStatus.arrived:
        return PrimaryActionPanel(
          label: 'Start work',
          icon: Icons.build_outlined,
          isLoading: _isSubmitting,
          onPressed: () => _transition(WorkOrderStatus.inProgress),
        );
      case WorkOrderStatus.inProgress:
        return PrimaryActionPanel(
          label: 'Complete work order',
          icon: Icons.check_circle_outline,
          isLoading: _isSubmitting,
          onPressed: () => _transition(WorkOrderStatus.completed),
          secondaryLabel: 'Pause',
          onSecondaryPressed: () => _transition(WorkOrderStatus.paused),
        );
      case WorkOrderStatus.paused:
        return PrimaryActionPanel(
          label: 'Resume work',
          icon: Icons.play_arrow_outlined,
          isLoading: _isSubmitting,
          onPressed: () => _transition(WorkOrderStatus.inProgress),
          secondaryLabel: 'Resume travel',
          onSecondaryPressed: () => _transition(WorkOrderStatus.travelling),
        );
      case WorkOrderStatus.completed:
      case WorkOrderStatus.cancelled:
        return const SizedBox.shrink();
    }
  }
}
