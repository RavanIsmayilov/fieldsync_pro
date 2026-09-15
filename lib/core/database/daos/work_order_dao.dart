import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';

part 'work_order_dao.g.dart';

@DriftAccessor(tables: [WorkOrders])
class WorkOrderDao extends DatabaseAccessor<AppDatabase> with _$WorkOrderDaoMixin {
  WorkOrderDao(super.db);

  Stream<List<WorkOrderEntity>> watchAllActive() =>
      (select(workOrders)..where((w) => w.isDeleted.equals(false))).watch();

  Future<List<WorkOrderEntity>> getAllActive() =>
      (select(workOrders)..where((w) => w.isDeleted.equals(false))).get();

  Future<WorkOrderEntity?> getById(String id) => (select(workOrders)..where((w) => w.id.equals(id))).getSingleOrNull();

  Stream<WorkOrderEntity?> watchById(String id) =>
      (select(workOrders)..where((w) => w.id.equals(id))).watchSingleOrNull();

  Future<void> upsertAll(List<WorkOrderEntity> items) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(workOrders, items);
    });
  }

  Future<void> upsertOne(WorkOrderEntity item) => into(workOrders).insertOnConflictUpdate(item);
}
