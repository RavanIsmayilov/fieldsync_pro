import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'evidence_item.freezed.dart';

@freezed
abstract class EvidenceItem with _$EvidenceItem {
  const factory EvidenceItem({
    required String id,
    required String workOrderId,
    required String localFilePath,
    required EvidenceType type,
    required DateTime capturedAt,
    required UploadStatus uploadStatus,
    required double uploadProgress,
    required int fileSizeBytes,
    required SyncStatus syncStatus,
    String? remoteUrl,
    String? caption,
    double? latitude,
    double? longitude,
  }) = _EvidenceItem;
}
