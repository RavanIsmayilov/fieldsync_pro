import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/errors/failure.dart';
import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/checklists/application/checklist_providers.dart';
import 'package:fieldsync_pro/features/evidence/application/evidence_providers.dart';
import 'package:fieldsync_pro/features/signature/application/signature_providers.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_providers.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:fieldsync_pro/features/work_orders/domain/work_order_completion_validator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WorkOrderStatusController {
  WorkOrderStatusController(this._ref);

  final Ref _ref;

  Future<Result<void>> transition(WorkOrder workOrder, WorkOrderStatus newStatus) async {
    if (newStatus == WorkOrderStatus.completed) {
      final completionCheck = await _validateCompletion(workOrder);
      if (!completionCheck.isComplete) {
        return Result<void>.failure(Failure.validation(completionCheck.blockingReasons.join(' ')));
      }
    }
    return _ref.read(workOrderRepositoryProvider).transitionStatus(workOrder.id, newStatus);
  }

  Future<CompletionCheckResult> _validateCompletion(WorkOrder workOrder) async {
    final checklistItems = await _ref.read(checklistRepositoryProvider).getForWorkOrder(workOrder.id);
    final evidenceItems = await _ref.read(evidenceRepositoryProvider).watchForWorkOrder(workOrder.id).first;
    final signature = await _ref.read(signatureRepositoryProvider).watchForWorkOrder(workOrder.id).first;
    final timeEntries = await _ref.read(timeEntryRepositoryProvider).watchForWorkOrder(workOrder.id).first;

    return WorkOrderCompletionValidator.validate(
      workOrder: workOrder,
      checklistItems: checklistItems,
      evidenceItems: evidenceItems,
      signature: signature,
      timeEntries: timeEntries,
    );
  }
}

final Provider<WorkOrderStatusController> workOrderStatusControllerProvider =
    Provider<WorkOrderStatusController>((ref) => WorkOrderStatusController(ref));
