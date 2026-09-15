import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';

part 'signature_dao.g.dart';

@DriftAccessor(tables: [Signatures])
class SignatureDao extends DatabaseAccessor<AppDatabase> with _$SignatureDaoMixin {
  SignatureDao(super.db);

  Stream<SignatureEntity?> watchForWorkOrder(String workOrderId) =>
      (select(signatures)..where((s) => s.workOrderId.equals(workOrderId) & s.isDeleted.equals(false)))
          .watchSingleOrNull();

  Future<void> upsertOne(SignatureEntity item) => into(signatures).insertOnConflictUpdate(item);
}
