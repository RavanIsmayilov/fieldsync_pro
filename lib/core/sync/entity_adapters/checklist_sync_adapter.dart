import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/daos/checklist_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/entity_sync_adapter.dart';

class ChecklistSyncAdapter implements EntitySyncAdapter {
  ChecklistSyncAdapter(this._dao);

  final ChecklistDao _dao;

  @override
  Future<Map<String, dynamic>?> getSnapshot(String entityId) async {
    final ChecklistItemEntity? entity =
        await (_dao.select(_dao.checklistItems)..where((c) => c.id.equals(entityId))).getSingleOrNull();
    if (entity == null) {
      return null;
    }
    return {'value': entity.value, 'completed': entity.completed};
  }

  @override
  Future<void> markSynced(String entityId, int serverRevision) => (_dao.update(_dao.checklistItems)
        ..where((c) => c.id.equals(entityId)))
      .write(ChecklistItemsCompanion(
        syncStatus: const Value(SyncStatus.synced),
        serverRevision: Value(serverRevision),
        lastSyncedAt: Value(DateTime.now()),
      ));

  @override
  Future<void> markConflict(String entityId) => (_dao.update(_dao.checklistItems)..where((c) => c.id.equals(entityId)))
      .write(const ChecklistItemsCompanion(syncStatus: Value(SyncStatus.conflict)));

  @override
  Future<void> applyResolvedFields(String entityId, Map<String, dynamic> resolvedFields, int newLocalRevision) async {
    ChecklistItemsCompanion companion = ChecklistItemsCompanion(
      localRevision: Value(newLocalRevision),
      syncStatus: const Value(SyncStatus.pending),
      lastModifiedAt: Value(DateTime.now()),
    );
    if (resolvedFields.containsKey('value')) {
      companion = companion.copyWith(value: Value(resolvedFields['value'] as String?));
    }
    if (resolvedFields.containsKey('completed')) {
      companion = companion.copyWith(completed: Value(resolvedFields['completed'] as bool));
    }
    await (_dao.update(_dao.checklistItems)..where((c) => c.id.equals(entityId))).write(companion);
  }
}
