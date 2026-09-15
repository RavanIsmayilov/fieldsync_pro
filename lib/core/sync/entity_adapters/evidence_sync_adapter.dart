import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/daos/evidence_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/entity_sync_adapter.dart';

class EvidenceSyncAdapter implements EntitySyncAdapter {
  EvidenceSyncAdapter(this._dao);

  final EvidenceDao _dao;

  @override
  Future<Map<String, dynamic>?> getSnapshot(String entityId) async {
    final EvidenceEntity? entity =
        await (_dao.select(_dao.evidenceItems)..where((e) => e.id.equals(entityId))).getSingleOrNull();
    if (entity == null) {
      return null;
    }
    return {'caption': entity.caption, 'remoteUrl': entity.remoteUrl};
  }

  @override
  Future<void> markSynced(String entityId, int serverRevision) => (_dao.update(_dao.evidenceItems)
        ..where((e) => e.id.equals(entityId)))
      .write(EvidenceItemsCompanion(
        syncStatus: const Value(SyncStatus.synced),
        serverRevision: Value(serverRevision),
        lastSyncedAt: Value(DateTime.now()),
        uploadStatus: const Value(UploadStatus.uploaded),
      ));

  @override
  Future<void> markConflict(String entityId) => (_dao.update(_dao.evidenceItems)..where((e) => e.id.equals(entityId)))
      .write(const EvidenceItemsCompanion(syncStatus: Value(SyncStatus.conflict)));

  @override
  Future<void> applyResolvedFields(String entityId, Map<String, dynamic> resolvedFields, int newLocalRevision) async {
    EvidenceItemsCompanion companion = EvidenceItemsCompanion(
      localRevision: Value(newLocalRevision),
      syncStatus: const Value(SyncStatus.pending),
      lastModifiedAt: Value(DateTime.now()),
    );
    if (resolvedFields.containsKey('caption')) {
      companion = companion.copyWith(caption: Value(resolvedFields['caption'] as String?));
    }
    await (_dao.update(_dao.evidenceItems)..where((e) => e.id.equals(entityId))).write(companion);
  }
}
