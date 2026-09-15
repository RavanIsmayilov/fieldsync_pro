import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';

abstract class WorkOrderRepository {
  Stream<List<WorkOrder>> watchAll();

  Stream<WorkOrder?> watchById(String id);

  Future<WorkOrder?> getById(String id);

  Future<Result<void>> transitionStatus(String id, WorkOrderStatus newStatus);

  Future<Result<void>> setConflictStrategyOverride(String id, ConflictFieldStrategy? strategy);
}
