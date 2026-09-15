import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/core/sync/sync_engine.dart';
import 'package:fieldsync_pro/features/sync_center/application/sync_center_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SyncCenterController {
  SyncCenterController(this._ref);

  final Ref _ref;

  Future<SyncRunState> runManualSync() async {
    final SyncRunState result = await _ref.read(syncEngineProvider).runSync();
    if (result == SyncRunState.success || result == SyncRunState.failedPartially) {
      _ref.read(lastSyncTimestampProvider.notifier).markNow();
    }
    return result;
  }

  Future<void> retryOperation(String queueEntryId) => _ref.read(syncQueueManagerProvider).retry(queueEntryId);

  Future<void> discardOperation(String queueEntryId) => _ref.read(syncQueueManagerProvider).discard(queueEntryId);

  Future<void> resolveConflict(ConflictRecordEntity conflict, bool useLocalValue) async {
    final String resolvedValue = useLocalValue ? conflict.localValue : conflict.serverValue;
    await _ref.read(syncEngineProvider).resolveConflictManually(conflict, resolvedValue, QueueOperationType.update);
  }
}

final Provider<SyncCenterController> syncCenterControllerProvider =
    Provider<SyncCenterController>((ref) => SyncCenterController(ref));
