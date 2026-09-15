import 'package:fieldsync_pro/core/database/app_database.dart';
import 'dart:io';

import 'package:fieldsync_pro/core/database/daos/signature_dao.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/sync/sync_queue_manager.dart';
import 'package:fieldsync_pro/core/utilities/id_generator.dart';
import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/signature/data/mappers/signature_mapper.dart';
import 'package:fieldsync_pro/features/signature/domain/entities/work_order_signature.dart';
import 'package:fieldsync_pro/features/signature/domain/repositories/signature_repository.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class SignatureRepositoryImpl implements SignatureRepository {
  SignatureRepositoryImpl(this._dao, this._syncQueueManager);

  final SignatureDao _dao;
  final SyncQueueManager _syncQueueManager;

  @override
  Stream<WorkOrderSignature?> watchForWorkOrder(String workOrderId) =>
      _dao.watchForWorkOrder(workOrderId).map((row) => row?.toDomain());

  @override
  Future<Result<WorkOrderSignature>> saveSignature({
    required String workOrderId,
    required String localFilePath,
    required String signerName,
    required bool consentConfirmed,
  }) async {
    final Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final Directory signatureDirectory = Directory(p.join(documentsDirectory.path, 'signatures'));
    if (!await signatureDirectory.exists()) {
      await signatureDirectory.create(recursive: true);
    }

    final String id = IdGenerator.generate();
    final String destinationPath = p.join(signatureDirectory.path, '$id.png');
    await File(localFilePath).copy(destinationPath);

    final DateTime now = DateTime.now();

    final entity = SignatureEntity(
      id: id,
      workOrderId: workOrderId,
      localFilePath: destinationPath,
      remoteUrl: null,
      signerName: signerName,
      consentConfirmed: consentConfirmed,
      signedAt: now,
      syncStatus: SyncStatus.pending,
      localRevision: 1,
      serverRevision: 0,
      lastModifiedAt: now,
      lastSyncedAt: null,
      isDeleted: false,
    );

    await _dao.upsertOne(entity);

    await _syncQueueManager.enqueue(
      entityType: QueueEntityType.signature,
      entityId: id,
      operation: QueueOperationType.create,
      data: {
        'workOrderId': workOrderId,
        'signerName': signerName,
        'consentConfirmed': consentConfirmed,
        '__localRevision': 1,
      },
    );

    return Result.success(entity.toDomain());
  }
}
