import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';

part 'customer_dao.g.dart';

@DriftAccessor(tables: [Customers])
class CustomerDao extends DatabaseAccessor<AppDatabase> with _$CustomerDaoMixin {
  CustomerDao(super.db);

  Stream<List<CustomerEntity>> watchAll() => (select(customers)..where((c) => c.isDeleted.equals(false))).watch();

  Future<CustomerEntity?> getById(String id) => (select(customers)..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<void> upsertAll(List<CustomerEntity> items) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(customers, items);
    });
  }

  Future<void> upsertOne(CustomerEntity item) => into(customers).insertOnConflictUpdate(item);
}
