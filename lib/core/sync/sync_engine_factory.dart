import 'package:dio/dio.dart';
import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/networking/api_config.dart';
import 'package:fieldsync_pro/core/networking/dio_client.dart';
import 'package:fieldsync_pro/core/networking/network_info.dart';
import 'package:fieldsync_pro/core/security/secure_token_storage.dart';
import 'package:fieldsync_pro/core/sync/adapters/demo_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/adapters/remote_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/adapters/rest_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/checklist_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/entity_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/evidence_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/note_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/signature_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/time_entry_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/work_order_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/sync_engine.dart';
import 'package:logger/logger.dart';

class SyncEngineFactory {
  const SyncEngineFactory._();

  static RemoteSyncAdapter buildRemoteAdapter(AppDatabase database, TokenStorage tokenStorage) {
    if (ApiConfig.demoMode) {
      return DemoSyncAdapter();
    }
    final Dio dio = DioClientFactory.create(tokenStorage: tokenStorage, logger: Logger());
    return RestSyncAdapter(dio);
  }

  static SyncEngine build({
    required AppDatabase database,
    required NetworkInfo networkInfo,
    required RemoteSyncAdapter remoteAdapter,
  }) {
    final Map<QueueEntityType, EntitySyncAdapter> entityAdapters = {
      QueueEntityType.workOrder: WorkOrderSyncAdapter(database.workOrderDao),
      QueueEntityType.checklistItem: ChecklistSyncAdapter(database.checklistDao),
      QueueEntityType.evidence: EvidenceSyncAdapter(database.evidenceDao),
      QueueEntityType.timeEntry: TimeEntrySyncAdapter(database.timeEntryDao),
      QueueEntityType.note: NoteSyncAdapter(database.noteDao),
      QueueEntityType.signature: SignatureSyncAdapter(database.signatureDao),
    };

    return SyncEngine(
      database: database,
      syncQueueDao: database.syncQueueDao,
      conflictDao: database.conflictDao,
      workOrderDao: database.workOrderDao,
      networkInfo: networkInfo,
      remoteAdapter: remoteAdapter,
      entityAdapters: entityAdapters,
    );
  }
}
