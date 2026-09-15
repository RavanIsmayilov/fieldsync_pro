import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/location/location_providers.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_filter_controller.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_filter_state.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_providers.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

class GroupedWorkOrders {
  const GroupedWorkOrders({required this.today, required this.upcoming, required this.completed});

  final List<WorkOrder> today;
  final List<WorkOrder> upcoming;
  final List<WorkOrder> completed;
}

final Provider<GroupedWorkOrders> filteredWorkOrdersProvider = Provider<GroupedWorkOrders>((ref) {
  final List<WorkOrder> all = ref.watch(allWorkOrdersProvider).valueOrNull ?? const [];
  final WorkOrderFilterState filter = ref.watch(workOrderFilterControllerProvider);
  final Position? position = ref.watch(currentPositionProvider).valueOrNull;

  Iterable<WorkOrder> filtered = all;

  if (filter.query.trim().isNotEmpty) {
    final String query = filter.query.trim().toLowerCase();
    filtered = filtered.where(
      (w) =>
          w.title.toLowerCase().contains(query) ||
          w.referenceNumber.toLowerCase().contains(query) ||
          w.siteAddress.toLowerCase().contains(query),
    );
  }

  if (filter.statuses.isNotEmpty) {
    filtered = filtered.where((w) => filter.statuses.contains(w.status));
  }

  if (filter.priorities.isNotEmpty) {
    filtered = filtered.where((w) => filter.priorities.contains(w.priority));
  }

  List<WorkOrder> sorted = filtered.toList();
  sorted = _sort(sorted, filter.sortMode, position);

  final DateTime now = DateTime.now();
  final DateTime todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);

  final List<WorkOrder> today = sorted
      .where((w) => w.isActive && !w.scheduledStart.isAfter(todayEnd))
      .toList();
  final List<WorkOrder> upcoming = sorted.where((w) => w.isActive && w.scheduledStart.isAfter(todayEnd)).toList();
  final List<WorkOrder> completed = sorted
      .where((w) => w.status == WorkOrderStatus.completed || w.status == WorkOrderStatus.cancelled)
      .toList();

  return GroupedWorkOrders(today: today, upcoming: upcoming, completed: completed);
});

List<WorkOrder> _sort(List<WorkOrder> orders, WorkOrderSortMode mode, Position? position) {
  final List<WorkOrder> copy = [...orders];
  switch (mode) {
    case WorkOrderSortMode.schedule:
      copy.sort((a, b) => a.scheduledStart.compareTo(b.scheduledStart));
    case WorkOrderSortMode.urgency:
      const priorityWeight = {
        WorkOrderPriority.urgent: 0,
        WorkOrderPriority.high: 1,
        WorkOrderPriority.normal: 2,
        WorkOrderPriority.low: 3,
      };
      copy.sort((a, b) => priorityWeight[a.priority]!.compareTo(priorityWeight[b.priority]!));
    case WorkOrderSortMode.distance:
      if (position == null) {
        copy.sort((a, b) => a.scheduledStart.compareTo(b.scheduledStart));
      } else {
        copy.sort((a, b) {
          final double distanceA = a.latitude != null && a.longitude != null
              ? Geolocator.distanceBetween(position.latitude, position.longitude, a.latitude!, a.longitude!)
              : double.infinity;
          final double distanceB = b.latitude != null && b.longitude != null
              ? Geolocator.distanceBetween(position.latitude, position.longitude, b.latitude!, b.longitude!)
              : double.infinity;
          return distanceA.compareTo(distanceB);
        });
      }
  }
  return copy;
}
