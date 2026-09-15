import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/networking/network_info.dart';
import 'package:fieldsync_pro/core/security/secure_token_storage.dart';
import 'package:fieldsync_pro/core/sync/adapters/remote_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/sync_engine.dart';
import 'package:fieldsync_pro/core/sync/sync_engine_factory.dart';
import 'package:workmanager/workmanager.dart';

const String backgroundSyncTaskName = 'fieldsync.background_sync';
const String backgroundSyncUniqueName = 'fieldsync.background_sync.periodic';

class BackgroundSyncScheduler {
  const BackgroundSyncScheduler();

  Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher);
  }

  Future<void> schedulePeriodic() async {
    await Workmanager().registerPeriodicTask(
      backgroundSyncUniqueName,
      backgroundSyncTaskName,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingWorkPolicy.keep,
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(minutes: 1),
    );
  }

  Future<void> cancel() async {
    await Workmanager().cancelByUniqueName(backgroundSyncUniqueName);
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    AppDatabase? database;
    try {
      database = AppDatabase();
      final TokenStorage tokenStorage = SecureTokenStorage();
      final NetworkInfo networkInfo = ConnectivityNetworkInfo();
      final RemoteSyncAdapter remoteAdapter = SyncEngineFactory.buildRemoteAdapter(database, tokenStorage);
      final SyncEngine engine = SyncEngineFactory.build(
        database: database,
        networkInfo: networkInfo,
        remoteAdapter: remoteAdapter,
      );
      await engine.runSync();
      await engine.dispose();
      return true;
    } catch (_) {
      return false;
    } finally {
      await database?.close();
    }
  });
}
