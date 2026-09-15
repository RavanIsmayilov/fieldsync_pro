import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';

part 'evidence_dao.g.dart';

@DriftAccessor(tables: [EvidenceItems])
class EvidenceDao extends DatabaseAccessor<AppDatabase> with _$EvidenceDaoMixin {
  EvidenceDao(super.db);

  Stream<List<EvidenceEntity>> watchForWorkOrder(String workOrderId) =>
      (select(evidenceItems)..where((e) => e.workOrderId.equals(workOrderId) & e.isDeleted.equals(false))).watch();

  Future<void> upsertOne(EvidenceEntity item) => into(evidenceItems).insertOnConflictUpdate(item);

  Future<void> upsertAll(List<EvidenceEntity> items) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(evidenceItems, items);
    });
  }

  Future<int> deleteById(String id) => (delete(evidenceItems)..where((e) => e.id.equals(id))).go();
}
