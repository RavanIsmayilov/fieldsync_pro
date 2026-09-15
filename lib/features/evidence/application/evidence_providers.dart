import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/features/evidence/data/repositories/evidence_repository_impl.dart';
import 'package:fieldsync_pro/features/evidence/data/services/evidence_file_service.dart';
import 'package:fieldsync_pro/features/evidence/domain/entities/evidence_item.dart';
import 'package:fieldsync_pro/features/evidence/domain/repositories/evidence_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<EvidenceFileService> evidenceFileServiceProvider =
    Provider<EvidenceFileService>((ref) => const EvidenceFileService());

final Provider<EvidenceRepository> evidenceRepositoryProvider = Provider<EvidenceRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return EvidenceRepositoryImpl(
    database.evidenceDao,
    ref.watch(syncQueueManagerProvider),
    ref.watch(evidenceFileServiceProvider),
  );
});

final StreamProviderFamily<List<EvidenceItem>, String> evidenceForWorkOrderProvider =
    StreamProvider.family<List<EvidenceItem>, String>((ref, workOrderId) {
  return ref.watch(evidenceRepositoryProvider).watchForWorkOrder(workOrderId);
});
