import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/core/sync/sync_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final StreamProvider<List<SyncQueueEntry>> pendingOperationsProvider = StreamProvider<List<SyncQueueEntry>>((ref) {
  return ref.watch(syncQueueManagerProvider).watchPending();
});

final StreamProvider<List<SyncQueueEntry>> failedOperationsProvider = StreamProvider<List<SyncQueueEntry>>((ref) {
  return ref.watch(syncQueueManagerProvider).watchFailed();
});

final StreamProvider<List<ConflictRecordEntity>> unresolvedConflictsProvider =
    StreamProvider<List<ConflictRecordEntity>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database.conflictDao.watchUnresolved();
});

final StreamProvider<SyncProgress> syncProgressProvider = StreamProvider<SyncProgress>((ref) {
  return ref.watch(syncEngineProvider).progress;
});

final NotifierProvider<LastSyncTimestamp, DateTime?> lastSyncTimestampProvider =
    NotifierProvider<LastSyncTimestamp, DateTime?>(LastSyncTimestamp.new);

class LastSyncTimestamp extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void markNow() => state = DateTime.now();
}
