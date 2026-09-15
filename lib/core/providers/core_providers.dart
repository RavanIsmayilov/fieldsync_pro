import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/networking/network_info.dart';
import 'package:fieldsync_pro/core/permissions/permission_service.dart';
import 'package:fieldsync_pro/core/security/biometric_service.dart';
import 'package:fieldsync_pro/core/security/secure_token_storage.dart';
import 'package:fieldsync_pro/core/sync/adapters/remote_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/sync_engine.dart';
import 'package:fieldsync_pro/core/sync/sync_engine_factory.dart';
import 'package:fieldsync_pro/core/sync/sync_queue_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((ref) {
  final AppDatabase database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final Provider<TokenStorage> tokenStorageProvider = Provider<TokenStorage>((ref) => SecureTokenStorage());

final Provider<BiometricService> biometricServiceProvider = Provider<BiometricService>((ref) => BiometricService());

final Provider<PermissionService> permissionServiceProvider = Provider<PermissionService>((ref) => const PermissionService());

final Provider<NetworkInfo> networkInfoProvider = Provider<NetworkInfo>((ref) => ConnectivityNetworkInfo());

final StreamProvider<bool> connectivityStatusProvider = StreamProvider<bool>((ref) {
  final NetworkInfo networkInfo = ref.watch(networkInfoProvider);
  return networkInfo.onConnectivityChanged;
});

final Provider<RemoteSyncAdapter> remoteSyncAdapterProvider = Provider<RemoteSyncAdapter>((ref) {
  final AppDatabase database = ref.watch(appDatabaseProvider);
  final TokenStorage tokenStorage = ref.watch(tokenStorageProvider);
  return SyncEngineFactory.buildRemoteAdapter(database, tokenStorage);
});

final Provider<SyncEngine> syncEngineProvider = Provider<SyncEngine>((ref) {
  final AppDatabase database = ref.watch(appDatabaseProvider);
  final NetworkInfo networkInfo = ref.watch(networkInfoProvider);
  final RemoteSyncAdapter adapter = ref.watch(remoteSyncAdapterProvider);
  final SyncEngine engine = SyncEngineFactory.build(database: database, networkInfo: networkInfo, remoteAdapter: adapter);
  ref.onDispose(engine.dispose);
  return engine;
});

final Provider<SyncQueueManager> syncQueueManagerProvider = Provider<SyncQueueManager>((ref) {
  final AppDatabase database = ref.watch(appDatabaseProvider);
  return SyncQueueManager(database.syncQueueDao);
});
