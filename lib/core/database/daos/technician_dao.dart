import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';

part 'technician_dao.g.dart';

@DriftAccessor(tables: [Technicians])
class TechnicianDao extends DatabaseAccessor<AppDatabase> with _$TechnicianDaoMixin {
  TechnicianDao(super.db);

  Future<void> upsertAll(List<TechnicianEntity> items) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(technicians, items);
    });
  }
}
