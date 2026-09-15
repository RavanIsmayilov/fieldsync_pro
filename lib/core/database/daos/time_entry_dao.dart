import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';

part 'time_entry_dao.g.dart';

@DriftAccessor(tables: [TimeEntries])
class TimeEntryDao extends DatabaseAccessor<AppDatabase> with _$TimeEntryDaoMixin {
  TimeEntryDao(super.db);

  Stream<List<TimeEntryEntity>> watchForWorkOrder(String workOrderId) =>
      (select(timeEntries)..where((t) => t.workOrderId.equals(workOrderId))).watch();

  Future<TimeEntryEntity?> getActiveEntry(String workOrderId) =>
      (select(timeEntries)..where((t) => t.workOrderId.equals(workOrderId) & t.endedAt.isNull())).getSingleOrNull();

  Future<void> upsertOne(TimeEntryEntity item) => into(timeEntries).insertOnConflictUpdate(item);
}
