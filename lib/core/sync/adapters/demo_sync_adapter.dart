import 'dart:math';

import 'package:fieldsync_pro/core/sync/adapters/remote_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/models/sync_operation_payload.dart';

class DemoSyncAdapter implements RemoteSyncAdapter {
  DemoSyncAdapter();

  final Map<String, int> _serverRevisions = {};
  final Map<String, Map<String, dynamic>> _serverState = {};
  final Map<String, SyncPushResult> _processedIdempotencyKeys = {};
  final Random _random = Random();

  @override
  bool get isConfigured => true;

  String _key(SyncOperationPayload payload) => '${payload.entityType.name}:${payload.entityId}';

  @override
  Future<SyncPushResult> pushOperation(SyncOperationPayload payload) async {
    await Future<void>.delayed(Duration(milliseconds: 350 + _random.nextInt(500)));

    final SyncPushResult? cached = _processedIdempotencyKeys[payload.idempotencyKey];
    if (cached != null) {
      return cached;
    }

    final String key = _key(payload);
    final int currentServerRevision = _serverRevisions[key] ?? 0;

    final bool isStale = payload.localRevision <= currentServerRevision && currentServerRevision > 0;

    if (isStale) {
      final Map<String, dynamic> serverData = _serverState[key] ?? payload.data;
      final SyncPushResult result = SyncPushResult.conflict(
        serverValues: serverData,
        serverRevision: currentServerRevision,
      );
      _processedIdempotencyKeys[payload.idempotencyKey] = result;
      return result;
    }

    final int nextRevision = currentServerRevision + 1;
    _serverRevisions[key] = nextRevision;
    _serverState[key] = {...?_serverState[key], ...payload.data};

    final SyncPushResult result = SyncPushResult.accepted(serverRevision: nextRevision);
    _processedIdempotencyKeys[payload.idempotencyKey] = result;
    return result;
  }

  void seedServerRevision(String entityType, String entityId, int revision, Map<String, dynamic> data) {
    final String key = '$entityType:$entityId';
    _serverRevisions[key] = revision;
    _serverState[key] = data;
  }
}
