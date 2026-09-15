import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/features/evidence/domain/entities/evidence_item.dart';

extension EvidenceMapper on EvidenceEntity {
  EvidenceItem toDomain() => EvidenceItem(
        id: id,
        workOrderId: workOrderId,
        localFilePath: localFilePath,
        remoteUrl: remoteUrl,
        type: type,
        caption: caption,
        capturedAt: capturedAt,
        latitude: latitude,
        longitude: longitude,
        uploadStatus: uploadStatus,
        uploadProgress: uploadProgress,
        fileSizeBytes: fileSizeBytes,
        syncStatus: syncStatus,
      );
}
