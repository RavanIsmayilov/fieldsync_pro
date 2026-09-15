import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';

part 'note_dao.g.dart';

@DriftAccessor(tables: [WorkOrderNotes])
class NoteDao extends DatabaseAccessor<AppDatabase> with _$NoteDaoMixin {
  NoteDao(super.db);

  Stream<List<WorkOrderNoteEntity>> watchForWorkOrder(String workOrderId) =>
      (select(workOrderNotes)
            ..where((n) => n.workOrderId.equals(workOrderId) & n.isDeleted.equals(false))
            ..orderBy([(n) => OrderingTerm.desc(n.createdAt)]))
          .watch();

  Future<void> upsertOne(WorkOrderNoteEntity item) => into(workOrderNotes).insertOnConflictUpdate(item);
}
