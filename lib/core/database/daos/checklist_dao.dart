import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';

part 'checklist_dao.g.dart';

@DriftAccessor(tables: [ChecklistItems])
class ChecklistDao extends DatabaseAccessor<AppDatabase> with _$ChecklistDaoMixin {
  ChecklistDao(super.db);

  Stream<List<ChecklistItemEntity>> watchForWorkOrder(String workOrderId) =>
      (select(checklistItems)
            ..where((c) => c.workOrderId.equals(workOrderId) & c.isDeleted.equals(false))
            ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
          .watch();

  Future<List<ChecklistItemEntity>> getForWorkOrder(String workOrderId) =>
      (select(checklistItems)..where((c) => c.workOrderId.equals(workOrderId) & c.isDeleted.equals(false))).get();

  Future<void> upsertAll(List<ChecklistItemEntity> items) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(checklistItems, items);
    });
  }

  Future<void> upsertOne(ChecklistItemEntity item) => into(checklistItems).insertOnConflictUpdate(item);
}
