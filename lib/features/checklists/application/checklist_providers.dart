import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/features/checklists/data/repositories/checklist_repository_impl.dart';
import 'package:fieldsync_pro/features/checklists/domain/entities/checklist_item.dart';
import 'package:fieldsync_pro/features/checklists/domain/repositories/checklist_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<ChecklistRepository> checklistRepositoryProvider = Provider<ChecklistRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return ChecklistRepositoryImpl(database.checklistDao, ref.watch(syncQueueManagerProvider));
});

final StreamProviderFamily<List<ChecklistItem>, String> checklistForWorkOrderProvider =
    StreamProvider.family<List<ChecklistItem>, String>((ref, workOrderId) {
  return ref.watch(checklistRepositoryProvider).watchForWorkOrder(workOrderId);
});
