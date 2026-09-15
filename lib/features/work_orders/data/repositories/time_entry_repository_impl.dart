import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:fieldsync_pro/core/database/daos/time_entry_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/errors/failure.dart';
import 'package:fieldsync_pro/core/sync/sync_queue_manager.dart';
import 'package:fieldsync_pro/core/utilities/id_generator.dart';
import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/work_orders/data/mappers/work_order_mapper.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/time_entry.dart';
import 'package:fieldsync_pro/features/work_orders/domain/repositories/time_entry_repository.dart';

class TimeEntryRepositoryImpl implements TimeEntryRepository {
  TimeEntryRepositoryImpl(this._dao, this._syncQueueManager);

  final TimeEntryDao _dao;
  final SyncQueueManager _syncQueueManager;

  @override
  Stream<List<TimeEntry>> watchForWorkOrder(String workOrderId) =>
      _dao.watchForWorkOrder(workOrderId).map((rows) => rows.map((row) => row.toDomain()).toList());

  @override
  Future<Result<void>> startEntry(String workOrderId, TimeEntryType type) async {
    final TimeEntryEntity? active = await _dao.getActiveEntry(workOrderId);
    if (active != null) {
      return const Result.failure(Failure.validation('A timer is already running for this work order.'));
    }

    final String id = IdGenerator.generate();
    final DateTime now = DateTime.now();

    await _dao.upsertOne(
      TimeEntryEntity(
        id: id,
        workOrderId: workOrderId,
        type: type,
        startedAt: now,
        endedAt: null,
        syncStatus: SyncStatus.pending,
        localRevision: 1,
        serverRevision: 0,
        lastModifiedAt: now,
        lastSyncedAt: null,
        isDeleted: false,
      ),
    );

    await _syncQueueManager.enqueue(
      entityType: QueueEntityType.timeEntry,
      entityId: id,
      operation: QueueOperationType.create,
      data: {
        'workOrderId': workOrderId,
        'type': type.name,
        'startedAt': now.toIso8601String(),
        '__localRevision': 1,
      },
    );

    return const Result.success(null);
  }

  @override
  Future<Result<void>> stopActiveEntry(String workOrderId) async {
    final TimeEntryEntity? active = await _dao.getActiveEntry(workOrderId);
    if (active == null) {
      return const Result.failure(Failure.validation('No active timer to stop.'));
    }

    final DateTime now = DateTime.now();
    final int nextRevision = active.localRevision + 1;

    await (_dao.update(_dao.timeEntries)..where((t) => t.id.equals(active.id))).write(
      TimeEntriesCompanion(
        endedAt: Value(now),
        lastModifiedAt: Value(now),
        localRevision: Value(nextRevision),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );

    await _syncQueueManager.enqueue(
      entityType: QueueEntityType.timeEntry,
      entityId: active.id,
      operation: QueueOperationType.update,
      data: {'workOrderId': workOrderId, 'endedAt': now.toIso8601String(), '__localRevision': nextRevision},
    );

    return const Result.success(null);
  }
}
