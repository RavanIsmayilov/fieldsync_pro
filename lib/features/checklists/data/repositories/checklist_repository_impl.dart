import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:collection/collection.dart';
import 'package:drift/drift.dart' show Value;
import 'package:fieldsync_pro/core/database/daos/checklist_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/errors/failure.dart';
import 'package:fieldsync_pro/core/sync/sync_queue_manager.dart';
import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/checklists/data/mappers/checklist_item_mapper.dart';
import 'package:fieldsync_pro/features/checklists/domain/entities/checklist_item.dart';
import 'package:fieldsync_pro/features/checklists/domain/repositories/checklist_repository.dart';

class ChecklistRepositoryImpl implements ChecklistRepository {
  ChecklistRepositoryImpl(this._dao, this._syncQueueManager);

  final ChecklistDao _dao;
  final SyncQueueManager _syncQueueManager;

  @override
  Stream<List<ChecklistItem>> watchForWorkOrder(String workOrderId) =>
      _dao.watchForWorkOrder(workOrderId).map((rows) => rows.map((row) => row.toDomain()).toList());

  @override
  Future<List<ChecklistItem>> getForWorkOrder(String workOrderId) async =>
      (await _dao.getForWorkOrder(workOrderId)).map((row) => row.toDomain()).toList();

  @override
  Future<Result<void>> updateResponse(String itemId, {String? value, bool? completed}) async {
    final List<ChecklistItemEntity> all = await _dao.select(_dao.checklistItems).get();
    final ChecklistItemEntity? current = all.where((e) => e.id == itemId).firstOrNull;
    if (current == null) {
      return const Result.failure(Failure.notFound('Checklist item not found.'));
    }

    final DateTime now = DateTime.now();
    final int nextRevision = current.localRevision + 1;

    await (_dao.update(_dao.checklistItems)..where((c) => c.id.equals(itemId))).write(
      ChecklistItemsCompanion(
        value: value != null ? Value(value) : const Value.absent(),
        completed: completed != null ? Value(completed) : const Value.absent(),
        lastModifiedAt: Value(now),
        localRevision: Value(nextRevision),
        syncStatus: const Value(SyncStatus.pending),
      ),
    );

    final Map<String, dynamic> payload = {'workOrderId': current.workOrderId, '__localRevision': nextRevision};
    if (value != null) {
      payload['value'] = value;
    }
    if (completed != null) {
      payload['completed'] = completed;
    }

    await _syncQueueManager.enqueue(
      entityType: QueueEntityType.checklistItem,
      entityId: itemId,
      operation: QueueOperationType.update,
      data: payload,
    );

    return const Result.success(null);
  }
}
