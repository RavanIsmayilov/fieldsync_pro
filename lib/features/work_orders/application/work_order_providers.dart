import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/features/work_orders/data/repositories/time_entry_repository_impl.dart';
import 'package:fieldsync_pro/features/work_orders/data/repositories/work_order_note_repository_impl.dart';
import 'package:fieldsync_pro/features/work_orders/data/repositories/work_order_repository_impl.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/time_entry.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order_note.dart';
import 'package:fieldsync_pro/features/work_orders/domain/repositories/time_entry_repository.dart';
import 'package:fieldsync_pro/features/work_orders/domain/repositories/work_order_note_repository.dart';
import 'package:fieldsync_pro/features/work_orders/domain/repositories/work_order_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<WorkOrderRepository> workOrderRepositoryProvider = Provider<WorkOrderRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return WorkOrderRepositoryImpl(database.workOrderDao, ref.watch(syncQueueManagerProvider));
});

final Provider<TimeEntryRepository> timeEntryRepositoryProvider = Provider<TimeEntryRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return TimeEntryRepositoryImpl(database.timeEntryDao, ref.watch(syncQueueManagerProvider));
});

final Provider<WorkOrderNoteRepository> workOrderNoteRepositoryProvider = Provider<WorkOrderNoteRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return WorkOrderNoteRepositoryImpl(database.noteDao, ref.watch(syncQueueManagerProvider));
});

final StreamProvider<List<WorkOrder>> allWorkOrdersProvider = StreamProvider<List<WorkOrder>>((ref) {
  return ref.watch(workOrderRepositoryProvider).watchAll();
});

final StreamProviderFamily<WorkOrder?, String> workOrderByIdProvider =
    StreamProvider.family<WorkOrder?, String>((ref, id) {
  return ref.watch(workOrderRepositoryProvider).watchById(id);
});

final StreamProviderFamily<List<TimeEntry>, String> timeEntryProviderFor =
    StreamProvider.family<List<TimeEntry>, String>((ref, workOrderId) {
  return ref.watch(timeEntryRepositoryProvider).watchForWorkOrder(workOrderId);
});

final StreamProviderFamily<List<WorkOrderNote>, String> notesForWorkOrderProvider =
    StreamProvider.family<List<WorkOrderNote>, String>((ref, workOrderId) {
  return ref.watch(workOrderNoteRepositoryProvider).watchForWorkOrder(workOrderId);
});
