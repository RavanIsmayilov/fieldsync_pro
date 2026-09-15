import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';

part 'sync_queue_dao.g.dart';

@DriftAccessor(tables: [SyncQueueEntries])
class SyncQueueDao extends DatabaseAccessor<AppDatabase> with _$SyncQueueDaoMixin {
  SyncQueueDao(super.db);

  Stream<List<SyncQueueEntry>> watchPending() =>
      (select(syncQueueEntries)
            ..where((q) => q.isFailed.equals(false))
            ..orderBy([(q) => OrderingTerm.asc(q.createdAt)]))
          .watch();

  Future<List<SyncQueueEntry>> getReadyToSend(DateTime now) => (select(syncQueueEntries)
        ..where((q) =>
            q.isFailed.equals(false) & (q.nextAttemptAt.isNull() | q.nextAttemptAt.isSmallerOrEqualValue(now)))
        ..orderBy([(q) => OrderingTerm.asc(q.createdAt)]))
      .get();

  Stream<List<SyncQueueEntry>> watchFailedOperations() =>
      (select(syncQueueEntries)..where((q) => q.isFailed.equals(true))).watch();

  Future<void> enqueue(SyncQueueEntriesCompanion entry) => into(syncQueueEntries).insertOnConflictUpdate(entry);

  Future<int> removeById(String id) => (delete(syncQueueEntries)..where((q) => q.id.equals(id))).go();

  Future<int> markFailed(String id, String error, DateTime nextAttemptAt, int attemptCount) =>
      (update(syncQueueEntries)..where((q) => q.id.equals(id))).write(
        SyncQueueEntriesCompanion(
          lastError: Value(error),
          nextAttemptAt: Value(nextAttemptAt),
          attemptCount: Value(attemptCount),
          isFailed: Value(attemptCount >= 5),
        ),
      );

  Future<int> markAsAbandoned(String id) => (update(syncQueueEntries)..where((q) => q.id.equals(id))).write(
        const SyncQueueEntriesCompanion(isFailed: Value(true)),
      );

  Future<int> resetForRetry(String id) => (update(syncQueueEntries)..where((q) => q.id.equals(id))).write(
        const SyncQueueEntriesCompanion(isFailed: Value(false), attemptCount: Value(0), nextAttemptAt: Value(null)),
      );
}
