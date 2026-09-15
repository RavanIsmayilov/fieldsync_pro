import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'work_order_signature.freezed.dart';

@freezed
abstract class WorkOrderSignature with _$WorkOrderSignature {
  const factory WorkOrderSignature({
    required String id,
    required String workOrderId,
    required String localFilePath,
    required String signerName,
    required bool consentConfirmed,
    required DateTime signedAt,
    required SyncStatus syncStatus,
    String? remoteUrl,
  }) = _WorkOrderSignature;
}
