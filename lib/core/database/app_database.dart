import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/connection/database_connection.dart';
import 'package:fieldsync_pro/core/database/daos/checklist_dao.dart';
import 'package:fieldsync_pro/core/database/daos/conflict_dao.dart';
import 'package:fieldsync_pro/core/database/daos/customer_dao.dart';
import 'package:fieldsync_pro/core/database/daos/evidence_dao.dart';
import 'package:fieldsync_pro/core/database/daos/note_dao.dart';
import 'package:fieldsync_pro/core/database/daos/signature_dao.dart';
import 'package:fieldsync_pro/core/database/daos/sync_queue_dao.dart';
import 'package:fieldsync_pro/core/database/daos/technician_dao.dart';
import 'package:fieldsync_pro/core/database/daos/time_entry_dao.dart';
import 'package:fieldsync_pro/core/database/daos/work_order_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Technicians,
    Customers,
    WorkOrders,
    ChecklistItems,
    EvidenceItems,
    TimeEntries,
    WorkOrderNotes,
    Signatures,
    SyncQueueEntries,
    ConflictRecords,
  ],
  daos: [
    TechnicianDao,
    CustomerDao,
    WorkOrderDao,
    ChecklistDao,
    EvidenceDao,
    TimeEntryDao,
    NoteDao,
    SignatureDao,
    SyncQueueDao,
    ConflictDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator migrator) async {
          await migrator.createAll();
        },
        onUpgrade: (Migrator migrator, int from, int to) async {},
      );

  Future<void> clearAllData() async {
    await transaction(() async {
      for (final TableInfo<Table, dynamic> table in allTables) {
        await delete(table).go();
      }
    });
  }
}
