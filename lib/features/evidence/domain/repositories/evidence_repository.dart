import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/evidence/domain/entities/evidence_item.dart';

abstract class EvidenceRepository {
  Stream<List<EvidenceItem>> watchForWorkOrder(String workOrderId);

  Future<Result<EvidenceItem>> addEvidence({
    required String workOrderId,
    required String localFilePath,
    required EvidenceType type,
    String? caption,
    double? latitude,
    double? longitude,
  });

  Future<Result<void>> updateCaption(String evidenceId, String caption);

  Future<Result<void>> remove(String evidenceId);

  Future<Result<void>> retryUpload(String evidenceId);
}
