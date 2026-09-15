import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_filter_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WorkOrderFilterController extends Notifier<WorkOrderFilterState> {
  @override
  WorkOrderFilterState build() => const WorkOrderFilterState();

  void setQuery(String query) => state = state.copyWith(query: query);

  void toggleStatus(WorkOrderStatus status) {
    final Set<WorkOrderStatus> updated = {...state.statuses};
    updated.contains(status) ? updated.remove(status) : updated.add(status);
    state = state.copyWith(statuses: updated);
  }

  void togglePriority(WorkOrderPriority priority) {
    final Set<WorkOrderPriority> updated = {...state.priorities};
    updated.contains(priority) ? updated.remove(priority) : updated.add(priority);
    state = state.copyWith(priorities: updated);
  }

  void setSortMode(WorkOrderSortMode mode) => state = state.copyWith(sortMode: mode);

  void clearFilters() => state = const WorkOrderFilterState();
}

final NotifierProvider<WorkOrderFilterController, WorkOrderFilterState> workOrderFilterControllerProvider =
    NotifierProvider<WorkOrderFilterController, WorkOrderFilterState>(WorkOrderFilterController.new);
