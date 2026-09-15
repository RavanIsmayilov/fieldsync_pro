import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:fieldsync_pro/core/database/daos/work_order_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/errors/failure.dart';
import 'package:fieldsync_pro/core/sync/sync_queue_manager.dart';
import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/work_orders/data/mappers/work_order_mapper.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:fieldsync_pro/features/work_orders/domain/repositories/work_order_repository.dart';
import 'package:fieldsync_pro/features/work_orders/domain/work_order_state_machine.dart';

class WorkOrderRepositoryImpl implements WorkOrderRepository {
  WorkOrderRepositoryImpl(this._dao, this._syncQueueManager);

  final WorkOrderDao _dao;
  final SyncQueueManager _syncQueueManager;

  @override
  Stream<List<WorkOrder>> watchAll() =>
      _dao.watchAllActive().map((rows) => rows.map((row) => row.toDomain()).toList());

  @override
  Stream<WorkOrder?> watchById(String id) => _dao.watchById(id).map((row) => row?.toDomain());

  @override
  Future<WorkOrder?> getById(String id) async => (await _dao.getById(id))?.toDomain();

  @override
  Future<Result<void>> transitionStatus(String id, WorkOrderStatus newStatus) async {
    final WorkOrderEntity? current = await _dao.getById(id);
    if (current == null) {
      return const Result.failure(Failure.notFound('Work order not found.'));
    }

    try {
      WorkOrderStateMachine.validateTransition(current.status, newStatus);
    } on InvalidTransitionException catch (error) {
      return Result.failure(Failure.validation(error.message));
    }

    final DateTime now = DateTime.now();
    await (_dao.update(_dao.workOrders)..where((w) => w.id.equals(id))).write(
      WorkOrdersCompanion(
        status: Value(newStatus),
        lastModifiedAt: Value(now),
        localRevision: Value(current.localRevision + 1),
        syncStatus: const Value(SyncStatus.pending),
        completedAt: newStatus == WorkOrderStatus.completed ? Value(now) : const Value.absent(),
      ),
    );

    await _syncQueueManager.enqueue(
      entityType: QueueEntityType.workOrder,
      entityId: id,
      operation: QueueOperationType.update,
      data: {'status': newStatus.name, '__localRevision': current.localRevision + 1},
    );

    return const Result.success(null);
  }

  @override
  Future<Result<void>> setConflictStrategyOverride(String id, ConflictFieldStrategy? strategy) async {
    await (_dao.update(_dao.workOrders)..where((w) => w.id.equals(id))).write(
      WorkOrdersCompanion(conflictStrategyOverride: Value(strategy?.name)),
    );
    return const Result.success(null);
  }
}
