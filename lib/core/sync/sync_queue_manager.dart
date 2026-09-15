import 'package:fieldsync_pro/core/database/app_database.dart';
import 'dart:convert';

import 'package:fieldsync_pro/core/database/daos/sync_queue_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/utilities/id_generator.dart';

class SyncQueueManager {
  SyncQueueManager(this._syncQueueDao);

  final SyncQueueDao _syncQueueDao;

  Future<void> enqueue({
    required QueueEntityType entityType,
    required String entityId,
    required QueueOperationType operation,
    required Map<String, dynamic> data,
    String? idempotencyKey,
  }) async {
    final String key = idempotencyKey ?? IdGenerator.generate();
    await _syncQueueDao.enqueue(
      SyncQueueEntriesCompanion.insert(
        id: IdGenerator.generate(),
        idempotencyKey: key,
        entityType: entityType,
        entityId: entityId,
        operation: operation,
        payload: jsonEncode(data),
        createdAt: DateTime.now(),
      ),
    );
  }

  Stream<List<SyncQueueEntry>> watchPending() => _syncQueueDao.watchPending();

  Stream<List<SyncQueueEntry>> watchFailed() => _syncQueueDao.watchFailedOperations();

  Future<void> retry(String queueEntryId) => _syncQueueDao.resetForRetry(queueEntryId);

  Future<void> discard(String queueEntryId) => _syncQueueDao.removeById(queueEntryId);
}
