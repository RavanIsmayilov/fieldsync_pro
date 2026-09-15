import 'package:dio/dio.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/networking/api_config.dart';
import 'package:fieldsync_pro/core/sync/adapters/remote_sync_adapter.dart';
import 'package:fieldsync_pro/core/sync/models/sync_operation_payload.dart';

class RestSyncAdapter implements RemoteSyncAdapter {
  RestSyncAdapter(this._dio);

  final Dio _dio;

  @override
  bool get isConfigured => !ApiConfig.demoMode;

  @override
  Future<SyncPushResult> pushOperation(SyncOperationPayload payload) async {
    final String resource = _resourcePathFor(payload.entityType);
    try {
      final Response<dynamic> response = await _dio.post<dynamic>(
        '/sync/$resource',
        data: {
          'idempotencyKey': payload.idempotencyKey,
          'operation': payload.operation.name,
          'entityId': payload.entityId,
          'localRevision': payload.localRevision,
          'data': payload.data,
        },
        options: Options(headers: {'Idempotency-Key': payload.idempotencyKey}),
      );

      final Map<String, dynamic> body = (response.data as Map<String, dynamic>?) ?? const {};
      final int serverRevision = body['serverRevision'] as int? ?? 0;
      return SyncPushResult.accepted(serverRevision: serverRevision);
    } on DioException catch (error) {
      if (error.response?.statusCode == 409) {
        final Map<String, dynamic> body = (error.response?.data as Map<String, dynamic>?) ?? const {};
        return SyncPushResult.conflict(
          serverValues: (body['serverValues'] as Map<String, dynamic>?) ?? const {},
          serverRevision: body['serverRevision'] as int? ?? 0,
        );
      }
      rethrow;
    }
  }

  String _resourcePathFor(QueueEntityType type) {
    switch (type) {
      case QueueEntityType.workOrder:
        return 'work-orders';
      case QueueEntityType.checklistItem:
        return 'checklist-items';
      case QueueEntityType.evidence:
        return 'evidence';
      case QueueEntityType.timeEntry:
        return 'time-entries';
      case QueueEntityType.note:
        return 'notes';
      case QueueEntityType.signature:
        return 'signatures';
    }
  }
}
