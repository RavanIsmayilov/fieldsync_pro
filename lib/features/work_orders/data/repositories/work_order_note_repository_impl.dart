import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/daos/note_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/sync/sync_queue_manager.dart';
import 'package:fieldsync_pro/core/utilities/id_generator.dart';
import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/work_orders/data/mappers/work_order_mapper.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order_note.dart';
import 'package:fieldsync_pro/features/work_orders/domain/repositories/work_order_note_repository.dart';

class WorkOrderNoteRepositoryImpl implements WorkOrderNoteRepository {
  WorkOrderNoteRepositoryImpl(this._dao, this._syncQueueManager);

  final NoteDao _dao;
  final SyncQueueManager _syncQueueManager;

  @override
  Stream<List<WorkOrderNote>> watchForWorkOrder(String workOrderId) =>
      _dao.watchForWorkOrder(workOrderId).map((rows) => rows.map((row) => row.toDomain()).toList());

  @override
  Future<Result<void>> addNote(String workOrderId, String authorId, String authorName, String text) async {
    final String id = IdGenerator.generate();
    final DateTime now = DateTime.now();

    await _dao.upsertOne(
      WorkOrderNoteEntity(
        id: id,
        workOrderId: workOrderId,
        authorId: authorId,
        authorName: authorName,
        noteText: text,
        createdAt: now,
        syncStatus: SyncStatus.pending,
        localRevision: 1,
        serverRevision: 0,
        lastModifiedAt: now,
        lastSyncedAt: null,
        isDeleted: false,
      ),
    );

    await _syncQueueManager.enqueue(
      entityType: QueueEntityType.note,
      entityId: id,
      operation: QueueOperationType.create,
      data: {'workOrderId': workOrderId, 'text': text, '__localRevision': 1},
    );

    return const Result.success(null);
  }
}
