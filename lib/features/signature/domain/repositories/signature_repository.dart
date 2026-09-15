import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/signature/domain/entities/work_order_signature.dart';

abstract class SignatureRepository {
  Stream<WorkOrderSignature?> watchForWorkOrder(String workOrderId);

  Future<Result<WorkOrderSignature>> saveSignature({
    required String workOrderId,
    required String localFilePath,
    required String signerName,
    required bool consentConfirmed,
  });
}
