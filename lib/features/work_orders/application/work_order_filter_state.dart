import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'work_order_filter_state.freezed.dart';

enum WorkOrderSortMode { schedule, urgency, distance }

@freezed
abstract class WorkOrderFilterState with _$WorkOrderFilterState {
  const factory WorkOrderFilterState({
    @Default('') String query,
    @Default(<WorkOrderStatus>{}) Set<WorkOrderStatus> statuses,
    @Default(<WorkOrderPriority>{}) Set<WorkOrderPriority> priorities,
    @Default(WorkOrderSortMode.schedule) WorkOrderSortMode sortMode,
  }) = _WorkOrderFilterState;
}
