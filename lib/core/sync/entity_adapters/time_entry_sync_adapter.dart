import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/daos/time_entry_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/entity_sync_adapter.dart';

class TimeEntrySyncAdapter implements EntitySyncAdapter {
  TimeEntrySyncAdapter(this._dao);

  final TimeEntryDao _dao;

  @override
  Future<Map<String, dynamic>?> getSnapshot(String entityId) async {
    final TimeEntryEntity? entity =
        await (_dao.select(_dao.timeEntries)..where((t) => t.id.equals(entityId))).getSingleOrNull();
    if (entity == null) {
      return null;
    }
    return {'endedAt': entity.endedAt?.toIso8601String()};
  }

  @override
  Future<void> markSynced(String entityId, int serverRevision) => (_dao.update(_dao.timeEntries)
        ..where((t) => t.id.equals(entityId)))
      .write(TimeEntriesCompanion(
        syncStatus: const Value(SyncStatus.synced),
        serverRevision: Value(serverRevision),
        lastSyncedAt: Value(DateTime.now()),
      ));

  @override
  Future<void> markConflict(String entityId) => (_dao.update(_dao.timeEntries)..where((t) => t.id.equals(entityId)))
      .write(const TimeEntriesCompanion(syncStatus: Value(SyncStatus.conflict)));

  @override
  Future<void> applyResolvedFields(String entityId, Map<String, dynamic> resolvedFields, int newLocalRevision) async {
    TimeEntriesCompanion companion = TimeEntriesCompanion(
      localRevision: Value(newLocalRevision),
      syncStatus: const Value(SyncStatus.pending),
      lastModifiedAt: Value(DateTime.now()),
    );
    if (resolvedFields.containsKey('endedAt') && resolvedFields['endedAt'] != null) {
      companion = companion.copyWith(endedAt: Value(DateTime.parse(resolvedFields['endedAt'] as String)));
    }
    await (_dao.update(_dao.timeEntries)..where((t) => t.id.equals(entityId))).write(companion);
  }
}
