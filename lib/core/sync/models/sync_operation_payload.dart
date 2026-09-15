import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_operation_payload.freezed.dart';
part 'sync_operation_payload.g.dart';

@freezed
abstract class SyncOperationPayload with _$SyncOperationPayload {
  const factory SyncOperationPayload({
    required String idempotencyKey,
    required QueueEntityType entityType,
    required String entityId,
    required QueueOperationType operation,
    required Map<String, dynamic> data,
    required int localRevision,
  }) = _SyncOperationPayload;

  factory SyncOperationPayload.fromJson(Map<String, dynamic> json) => _$SyncOperationPayloadFromJson(json);
}

@freezed
sealed class SyncPushResult with _$SyncPushResult {
  const factory SyncPushResult.accepted({required int serverRevision}) = SyncPushAccepted;

  const factory SyncPushResult.conflict({
    required Map<String, dynamic> serverValues,
    required int serverRevision,
  }) = SyncPushConflict;

  const factory SyncPushResult.rejected({required String reason}) = SyncPushRejected;
}
