import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/daos/signature_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/entity_sync_adapter.dart';

class SignatureSyncAdapter implements EntitySyncAdapter {
  SignatureSyncAdapter(this._dao);

  final SignatureDao _dao;

  @override
  Future<Map<String, dynamic>?> getSnapshot(String entityId) async {
    final SignatureEntity? entity =
        await (_dao.select(_dao.signatures)..where((s) => s.id.equals(entityId))).getSingleOrNull();
    if (entity == null) {
      return null;
    }
    return {'signerName': entity.signerName, 'consentConfirmed': entity.consentConfirmed};
  }

  @override
  Future<void> markSynced(String entityId, int serverRevision) => (_dao.update(_dao.signatures)
        ..where((s) => s.id.equals(entityId)))
      .write(SignaturesCompanion(
        syncStatus: const Value(SyncStatus.synced),
        serverRevision: Value(serverRevision),
        lastSyncedAt: Value(DateTime.now()),
      ));

  @override
  Future<void> markConflict(String entityId) => (_dao.update(_dao.signatures)..where((s) => s.id.equals(entityId)))
      .write(const SignaturesCompanion(syncStatus: Value(SyncStatus.conflict)));

  @override
  Future<void> applyResolvedFields(String entityId, Map<String, dynamic> resolvedFields, int newLocalRevision) async {
    SignaturesCompanion companion = SignaturesCompanion(
      localRevision: Value(newLocalRevision),
      syncStatus: const Value(SyncStatus.pending),
      lastModifiedAt: Value(DateTime.now()),
    );
    if (resolvedFields.containsKey('signerName')) {
      companion = companion.copyWith(signerName: Value(resolvedFields['signerName'] as String));
    }
    await (_dao.update(_dao.signatures)..where((s) => s.id.equals(entityId))).write(companion);
  }
}
