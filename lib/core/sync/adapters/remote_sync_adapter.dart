import 'package:fieldsync_pro/core/sync/models/sync_operation_payload.dart';

abstract class RemoteSyncAdapter {
  bool get isConfigured;

  Future<SyncPushResult> pushOperation(SyncOperationPayload payload);
}
