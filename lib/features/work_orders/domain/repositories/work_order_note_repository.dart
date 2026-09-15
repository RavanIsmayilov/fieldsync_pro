import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order_note.dart';

abstract class WorkOrderNoteRepository {
  Stream<List<WorkOrderNote>> watchForWorkOrder(String workOrderId);

  Future<Result<void>> addNote(String workOrderId, String authorId, String authorName, String text);
}
