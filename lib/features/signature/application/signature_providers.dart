import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/features/signature/data/repositories/signature_repository_impl.dart';
import 'package:fieldsync_pro/features/signature/domain/entities/work_order_signature.dart';
import 'package:fieldsync_pro/features/signature/domain/repositories/signature_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<SignatureRepository> signatureRepositoryProvider = Provider<SignatureRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return SignatureRepositoryImpl(database.signatureDao, ref.watch(syncQueueManagerProvider));
});

final StreamProviderFamily<WorkOrderSignature?, String> signatureForWorkOrderProvider =
    StreamProvider.family<WorkOrderSignature?, String>((ref, workOrderId) {
  return ref.watch(signatureRepositoryProvider).watchForWorkOrder(workOrderId);
});
