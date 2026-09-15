import 'package:fieldsync_pro/features/checklists/domain/entities/checklist_item.dart';
import 'package:fieldsync_pro/features/evidence/domain/entities/evidence_item.dart';
import 'package:fieldsync_pro/features/signature/domain/entities/work_order_signature.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/time_entry.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';

class CompletionCheckResult {
  const CompletionCheckResult({required this.isComplete, required this.blockingReasons});

  final bool isComplete;
  final List<String> blockingReasons;
}

class WorkOrderCompletionValidator {
  const WorkOrderCompletionValidator._();

  static CompletionCheckResult validate({
    required WorkOrder workOrder,
    required List<ChecklistItem> checklistItems,
    required List<EvidenceItem> evidenceItems,
    required WorkOrderSignature? signature,
    required List<TimeEntry> timeEntries,
  }) {
    final List<String> reasons = [];

    final List<ChecklistItem> incompleteRequired =
        checklistItems.where((item) => item.required && !item.completed).toList();
    if (incompleteRequired.isNotEmpty) {
      reasons.add('${incompleteRequired.length} required checklist item(s) are not complete.');
    }

    final List<ChecklistItem> missingRequiredEvidence = checklistItems.where((item) {
      if (!item.evidenceRequired) {
        return false;
      }
      return !evidenceItems.any((e) => e.workOrderId == workOrder.id);
    }).toList();
    if (missingRequiredEvidence.isNotEmpty) {
      reasons.add('Required evidence photos are missing for one or more checklist items.');
    }

    if (workOrder.signatureRequired && signature == null) {
      reasons.add('Customer signature is required to complete this work order.');
    }

    final bool hasActiveTimer = timeEntries.any((entry) => entry.isActive);
    if (hasActiveTimer) {
      reasons.add('Stop the active timer before completing this work order.');
    }

    return CompletionCheckResult(isComplete: reasons.isEmpty, blockingReasons: reasons);
  }
}
