import 'package:collection/collection.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_providers.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardSummary {
  const DashboardSummary({
    required this.todaysWorkOrders,
    required this.activeWorkOrder,
    required this.urgentWorkOrders,
    required this.upcoming,
    required this.completedToday,
    required this.totalToday,
  });

  final List<WorkOrder> todaysWorkOrders;
  final WorkOrder? activeWorkOrder;
  final List<WorkOrder> urgentWorkOrders;
  final List<WorkOrder> upcoming;
  final int completedToday;
  final int totalToday;

  double get completionRatio => totalToday == 0 ? 0 : completedToday / totalToday;
}

final Provider<DashboardSummary> dashboardSummaryProvider = Provider<DashboardSummary>((ref) {
  final List<WorkOrder> all = ref.watch(allWorkOrdersProvider).valueOrNull ?? const [];
  final DateTime now = DateTime.now();
  final DateTime todayStart = DateTime(now.year, now.month, now.day);
  final DateTime todayEnd = todayStart.add(const Duration(days: 1));

  final List<WorkOrder> todaysWorkOrders = all
      .where((w) => w.scheduledStart.isAfter(todayStart) && w.scheduledStart.isBefore(todayEnd))
      .toList()
    ..sort((a, b) => a.scheduledStart.compareTo(b.scheduledStart));

  final WorkOrder? activeWorkOrder = all.where((w) {
    return w.status == WorkOrderStatus.travelling ||
        w.status == WorkOrderStatus.arrived ||
        w.status == WorkOrderStatus.inProgress;
  }).firstOrNull;

  final List<WorkOrder> urgent = all
      .where((w) => w.isActive && (w.priority == WorkOrderPriority.urgent || w.isOverdue))
      .toList();

  final List<WorkOrder> upcoming = all.where((w) => w.isActive && w.scheduledStart.isAfter(todayEnd)).toList()
    ..sort((a, b) => a.scheduledStart.compareTo(b.scheduledStart));

  final int completedToday = todaysWorkOrders.where((w) => w.status == WorkOrderStatus.completed).length;

  return DashboardSummary(
    todaysWorkOrders: todaysWorkOrders,
    activeWorkOrder: activeWorkOrder,
    urgentWorkOrders: urgent,
    upcoming: upcoming.take(5).toList(),
    completedToday: completedToday,
    totalToday: todaysWorkOrders.length,
  );
});
