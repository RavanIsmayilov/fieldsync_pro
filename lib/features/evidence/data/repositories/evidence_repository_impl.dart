import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:fieldsync_pro/core/database/daos/evidence_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/errors/failure.dart';
import 'package:fieldsync_pro/core/sync/sync_queue_manager.dart';
import 'package:fieldsync_pro/core/utilities/id_generator.dart';
import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/evidence/data/mappers/evidence_mapper.dart';
import 'package:fieldsync_pro/features/evidence/data/services/evidence_file_service.dart';
import 'package:fieldsync_pro/features/evidence/domain/entities/evidence_item.dart';
import 'package:fieldsync_pro/features/evidence/domain/repositories/evidence_repository.dart';

class EvidenceRepositoryImpl implements EvidenceRepository {
  EvidenceRepositoryImpl(this._dao, this._syncQueueManager, this._fileService);

  final EvidenceDao _dao;
  final SyncQueueManager _syncQueueManager;
  final EvidenceFileService _fileService;

  @override
  Stream<List<EvidenceItem>> watchForWorkOrder(String workOrderId) =>
      _dao.watchForWorkOrder(workOrderId).map((rows) => rows.map((row) => row.toDomain()).toList());

  @override
  Future<Result<EvidenceItem>> addEvidence({
    required String workOrderId,
    required String localFilePath,
    required EvidenceType type,
    String? caption,
    double? latitude,
    double? longitude,
  }) async {
    if (!_fileService.isValidExtension(localFilePath)) {
      return const Result.failure(Failure.validation('This file type is not supported.'));
    }

    final String persistedPath =
        type == EvidenceType.photo ? (await _fileService.persistImage(localFilePath)) ?? localFilePath : await _fileService.persistFile(localFilePath);

    final int fileSize = await _fileService.fileSize(persistedPath);
    if (fileSize > EvidenceFileService.maxFileSizeBytes) {
      await _fileService.deleteFile(persistedPath);
      return const Result.failure(Failure.validation('File is too large. Maximum size is 15 MB.'));
    }

    final String id = IdGenerator.generate();
    final DateTime now = DateTime.now();

    final EvidenceEntity entity = EvidenceEntity(
      id: id,
      workOrderId: workOrderId,
      localFilePath: persistedPath,
      remoteUrl: null,
      type: type,
      caption: caption,
      capturedAt: now,
      latitude: latitude,
      longitude: longitude,
      uploadStatus: UploadStatus.notUploaded,
      uploadProgress: 0,
      fileSizeBytes: fileSize,
      syncStatus: SyncStatus.pending,
      localRevision: 1,
      serverRevision: 0,
      lastModifiedAt: now,
      lastSyncedAt: null,
      isDeleted: false,
    );

    await _dao.upsertOne(entity);

    await _syncQueueManager.enqueue(
      entityType: QueueEntityType.evidence,
      entityId: id,
      operation: QueueOperationType.create,
      data: {
        'workOrderId': workOrderId,
        'caption': caption,
        'type': type.name,
        '__localRevision': 1,
      },
    );

    return Result.success(entity.toDomain());
  }

  @override
  Future<Result<void>> updateCaption(String evidenceId, String caption) async {
    await (_dao.update(_dao.evidenceItems)..where((e) => e.id.equals(evidenceId))).write(
      EvidenceItemsCompanion(caption: Value(caption), syncStatus: const Value(SyncStatus.pending)),
    );
    await _syncQueueManager.enqueue(
      entityType: QueueEntityType.evidence,
      entityId: evidenceId,
      operation: QueueOperationType.update,
      data: {'caption': caption, '__localRevision': 1},
    );
    return const Result.success(null);
  }

  @override
  Future<Result<void>> remove(String evidenceId) async {
    await _dao.deleteById(evidenceId);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> retryUpload(String evidenceId) async {
    await (_dao.update(_dao.evidenceItems)..where((e) => e.id.equals(evidenceId))).write(
      const EvidenceItemsCompanion(uploadStatus: Value(UploadStatus.notUploaded), syncStatus: Value(SyncStatus.pending)),
    );
    return const Result.success(null);
  }
}
