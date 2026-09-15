import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/features/signature/domain/entities/work_order_signature.dart';

extension SignatureMapper on SignatureEntity {
  WorkOrderSignature toDomain() => WorkOrderSignature(
        id: id,
        workOrderId: workOrderId,
        localFilePath: localFilePath,
        remoteUrl: remoteUrl,
        signerName: signerName,
        consentConfirmed: consentConfirmed,
        signedAt: signedAt,
        syncStatus: syncStatus,
      );
}
