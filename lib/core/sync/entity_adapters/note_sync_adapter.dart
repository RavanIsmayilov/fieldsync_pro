import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/daos/note_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/entity_sync_adapter.dart';

class NoteSyncAdapter implements EntitySyncAdapter {
  NoteSyncAdapter(this._dao);

  final NoteDao _dao;

  @override
  Future<Map<String, dynamic>?> getSnapshot(String entityId) async {
    final WorkOrderNoteEntity? entity =
        await (_dao.select(_dao.workOrderNotes)..where((n) => n.id.equals(entityId))).getSingleOrNull();
    if (entity == null) {
      return null;
    }
    return {'text': entity.noteText};
  }

  @override
  Future<void> markSynced(String entityId, int serverRevision) => (_dao.update(_dao.workOrderNotes)
        ..where((n) => n.id.equals(entityId)))
      .write(WorkOrderNotesCompanion(
        syncStatus: const Value(SyncStatus.synced),
        serverRevision: Value(serverRevision),
        lastSyncedAt: Value(DateTime.now()),
      ));

  @override
  Future<void> markConflict(String entityId) => (_dao.update(_dao.workOrderNotes)..where((n) => n.id.equals(entityId)))
      .write(const WorkOrderNotesCompanion(syncStatus: Value(SyncStatus.conflict)));

  @override
  Future<void> applyResolvedFields(String entityId, Map<String, dynamic> resolvedFields, int newLocalRevision) async {
    WorkOrderNotesCompanion companion = WorkOrderNotesCompanion(
      localRevision: Value(newLocalRevision),
      syncStatus: const Value(SyncStatus.pending),
      lastModifiedAt: Value(DateTime.now()),
    );
    if (resolvedFields.containsKey('text')) {
      companion = companion.copyWith(noteText: Value(resolvedFields['text'] as String));
    }
    await (_dao.update(_dao.workOrderNotes)..where((n) => n.id.equals(entityId))).write(companion);
  }
}
