import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';

part 'conflict_dao.g.dart';

@DriftAccessor(tables: [ConflictRecords])
class ConflictDao extends DatabaseAccessor<AppDatabase> with _$ConflictDaoMixin {
  ConflictDao(super.db);

  Stream<List<ConflictRecordEntity>> watchUnresolved() =>
      (select(conflictRecords)..where((c) => c.resolved.equals(false))).watch();

  Future<List<ConflictRecordEntity>> getForWorkOrder(String workOrderId) =>
      (select(conflictRecords)..where((c) => c.workOrderId.equals(workOrderId) & c.resolved.equals(false))).get();

  Future<void> insertOne(ConflictRecordsCompanion entry) => into(conflictRecords).insertOnConflictUpdate(entry);

  Future<int> resolve(String id, String resolvedValue) => (update(conflictRecords)..where((c) => c.id.equals(id))).write(
        ConflictRecordsCompanion(resolved: const Value(true), resolvedValue: Value(resolvedValue)),
      );
}
