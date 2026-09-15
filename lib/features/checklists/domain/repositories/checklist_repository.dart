import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/checklists/domain/entities/checklist_item.dart';

abstract class ChecklistRepository {
  Stream<List<ChecklistItem>> watchForWorkOrder(String workOrderId);

  Future<List<ChecklistItem>> getForWorkOrder(String workOrderId);

  Future<Result<void>> updateResponse(String itemId, {String? value, bool? completed});
}
