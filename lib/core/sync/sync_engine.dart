import 'dart:async';
import 'dart:convert';

import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/daos/conflict_dao.dart';
import 'package:fieldsync_pro/core/database/daos/sync_queue_dao.dart';
import 'package:fieldsync_pro/core/database/daos/work_order_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/networking/network_info.dart';
import 'package:fieldsync_pro/core/sync/adapters/remote_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/backoff_calculator.dart';
import 'package:fieldsync_pro/core/sync/conflict/conflict_resolution_policy.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/entity_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/models/sync_operation_payload.dart';
import 'package:fieldsync_pro/core/utilities/id_generator.dart';

enum SyncRunState { idle, running, success, failedPartially, offline }

class SyncProgress {
  const SyncProgress({required this.state, required this.total, required this.completed});

  final SyncRunState state;
  final int total;
  final int completed;

  static const SyncProgress idle = SyncProgress(state: SyncRunState.idle, total: 0, completed: 0);
}

class SyncEngine {
  SyncEngine({
    required AppDatabase database,
    required SyncQueueDao syncQueueDao,
    required ConflictDao conflictDao,
    required WorkOrderDao workOrderDao,
    required NetworkInfo networkInfo,
    required RemoteSyncAdapter remoteAdapter,
    required Map<QueueEntityType, EntitySyncAdapter> entityAdapters,
    BackoffCalculator? backoffCalculator,
  })  : _database = database,
        _syncQueueDao = syncQueueDao,
        _conflictDao = conflictDao,
        _workOrderDao = workOrderDao,
        _networkInfo = networkInfo,
        _remoteAdapter = remoteAdapter,
        _entityAdapters = entityAdapters,
        _backoff = backoffCalculator ?? const BackoffCalculator();

  final AppDatabase _database;
  final SyncQueueDao _syncQueueDao;
  final ConflictDao _conflictDao;
  final WorkOrderDao _workOrderDao;
  final NetworkInfo _networkInfo;
  final RemoteSyncAdapter _remoteAdapter;
  final Map<QueueEntityType, EntitySyncAdapter> _entityAdapters;
  final BackoffCalculator _backoff;

  final StreamController<SyncProgress> _progressController = StreamController<SyncProgress>.broadcast();
  bool _isRunning = false;

  Stream<SyncProgress> get progress => _progressController.stream;

  Future<SyncRunState> runSync() async {
    if (_isRunning) {
      return SyncRunState.running;
    }

    final bool online = await _networkInfo.isConnected;
    if (!online) {
      _progressController.add(const SyncProgress(state: SyncRunState.offline, total: 0, completed: 0));
      return SyncRunState.offline;
    }

    _isRunning = true;
    try {
      final List<SyncQueueEntry> entries = await _syncQueueDao.getReadyToSend(DateTime.now());
      int completed = 0;
      bool anyFailed = false;

      _progressController.add(SyncProgress(state: SyncRunState.running, total: entries.length, completed: 0));

      for (final SyncQueueEntry entry in entries) {
        final bool success = await _processEntry(entry);
        if (!success) {
          anyFailed = true;
        }
        completed++;
        _progressController.add(SyncProgress(state: SyncRunState.running, total: entries.length, completed: completed));
      }

      final SyncRunState finalState = anyFailed ? SyncRunState.failedPartially : SyncRunState.success;
      _progressController.add(SyncProgress(state: finalState, total: entries.length, completed: completed));
      return finalState;
    } finally {
      _isRunning = false;
    }
  }

  Future<bool> _processEntry(SyncQueueEntry entry) async {
    final EntitySyncAdapter? adapter = _entityAdapters[entry.entityType];
    if (adapter == null) {
      await _syncQueueDao.removeById(entry.id);
      return false;
    }

    final Map<String, dynamic> data = jsonDecode(entry.payload) as Map<String, dynamic>;

    final int localRevision = data['__localRevision'] as int? ?? 1;
    final Map<String, dynamic> businessData = Map<String, dynamic>.from(data)..remove('__localRevision');

    final SyncOperationPayload payload = SyncOperationPayload(
      idempotencyKey: entry.idempotencyKey,
      entityType: entry.entityType,
      entityId: entry.entityId,
      operation: entry.operation,
      data: businessData,
      localRevision: localRevision,
    );

    try {
      final SyncPushResult result = await _remoteAdapter.pushOperation(payload);

      switch (result) {
        case SyncPushAccepted(:final serverRevision):
          await _database.transaction(() async {
            await adapter.markSynced(entry.entityId, serverRevision);
            await _syncQueueDao.removeById(entry.id);
          });
          return true;

        case SyncPushConflict(:final serverValues, :final serverRevision):
          await _database.transaction(() async {
            await _recordConflict(entry, businessData, serverValues, serverRevision, adapter);
            await _syncQueueDao.removeById(entry.id);
          });
          return true;

        case SyncPushRejected():
          await _syncQueueDao.markAsAbandoned(entry.id);
          return false;
      }
    } catch (error) {
      final int nextAttempt = entry.attemptCount + 1;
      await _syncQueueDao.markFailed(
        entry.id,
        error.toString(),
        DateTime.now().add(_backoff.nextDelay(nextAttempt)),
        nextAttempt,
      );
      return false;
    }
  }

  Future<void> _recordConflict(
    SyncQueueEntry entry,
    Map<String, dynamic> localData,
    Map<String, dynamic> serverValues,
    int serverRevision,
    EntitySyncAdapter adapter,
  ) async {
    ConflictFieldStrategy? override;
    String workOrderId = entry.entityId;
    if (entry.entityType != QueueEntityType.workOrder) {
      workOrderId = (localData['workOrderId'] as String?) ?? entry.entityId;
    }

    final WorkOrderEntity? workOrder = await _workOrderDao.getById(workOrderId);
    if (workOrder?.conflictStrategyOverride != null) {
      override = ConflictFieldStrategy.values.byName(workOrder!.conflictStrategyOverride!);
    }

    bool hasUnresolvedManualConflict = false;
    final Map<String, dynamic> autoResolved = {};

    for (final MapEntry<String, dynamic> field in localData.entries) {
      final dynamic serverValue = serverValues[field.key];
      final bool differs = serverValue != null && serverValue.toString() != field.value.toString();
      if (!differs) {
        continue;
      }

      final ConflictFieldStrategy strategy = ConflictResolutionPolicy.strategyFor(
        fieldName: field.key,
        touchedByBothSides: true,
        workOrderOverride: override,
      );

      if (strategy == ConflictFieldStrategy.manualMerge) {
        await _conflictDao.insertOne(
          ConflictRecordsCompanion.insert(
            id: IdGenerator.generate(),
            entityType: entry.entityType,
            entityId: entry.entityId,
            workOrderId: workOrderId,
            fieldName: field.key,
            localValue: field.value.toString(),
            serverValue: serverValue.toString(),
            suggestedStrategy: strategy,
            detectedAt: DateTime.now(),
          ),
        );
        hasUnresolvedManualConflict = true;
      } else if (strategy == ConflictFieldStrategy.localWins) {
        autoResolved[field.key] = field.value;
      } else {
        autoResolved[field.key] = serverValue;
      }
    }

    if (hasUnresolvedManualConflict) {
      await adapter.markConflict(entry.entityId);
    } else if (autoResolved.isNotEmpty) {
      await adapter.applyResolvedFields(entry.entityId, autoResolved, serverRevision + 1);
      await _requeue(entry.entityType, entry.entityId, entry.operation, autoResolved, serverRevision + 1);
    }
  }

  Future<void> resolveConflictManually(
    ConflictRecordEntity conflict,
    String resolvedValue,
    QueueOperationType operation,
  ) async {
    final EntitySyncAdapter? adapter = _entityAdapters[conflict.entityType];
    if (adapter == null) {
      return;
    }
    final WorkOrderEntity? workOrder = await _workOrderDao.getById(conflict.workOrderId);
    final int baseRevision = workOrder?.serverRevision ?? 0;
    final Map<String, dynamic> resolvedFields = {conflict.fieldName: resolvedValue};

    await adapter.applyResolvedFields(conflict.entityId, resolvedFields, baseRevision + 1);
    await _conflictDao.resolve(conflict.id, resolvedValue);
    await _requeue(conflict.entityType, conflict.entityId, operation, resolvedFields, baseRevision + 1);
  }

  Future<void> _requeue(
    QueueEntityType entityType,
    String entityId,
    QueueOperationType operation,
    Map<String, dynamic> fields,
    int localRevision,
  ) async {
    await _syncQueueDao.enqueue(
      SyncQueueEntriesCompanion.insert(
        id: IdGenerator.generate(),
        idempotencyKey: IdGenerator.generate(),
        entityType: entityType,
        entityId: entityId,
        operation: operation,
        payload: jsonEncode({...fields, '__localRevision': localRevision}),
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> dispose() async {
    await _progressController.close();
  }
}
