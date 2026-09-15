import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'work_order.freezed.dart';

@freezed
abstract class WorkOrder with _$WorkOrder {
  const factory WorkOrder({
    required String id,
    required String referenceNumber,
    required String title,
    required String description,
    required String customerId,
    required String assignedTechnicianId,
    required WorkOrderPriority priority,
    required WorkOrderStatus status,
    required DateTime scheduledStart,
    required DateTime scheduledEnd,
    required int estimatedDurationMinutes,
    required String siteAddress,
    required bool signatureRequired,
    required DateTime createdAt,
    required DateTime lastModifiedAt,
    required SyncStatus syncStatus,
    double? latitude,
    double? longitude,
    DateTime? completedAt,
    DateTime? lastSyncedAt,
    ConflictFieldStrategy? conflictStrategyOverride,
  }) = _WorkOrder;

  const WorkOrder._();

  bool get isActive => status != WorkOrderStatus.completed && status != WorkOrderStatus.cancelled;

  bool get isOverdue => isActive && DateTime.now().isAfter(scheduledEnd);
}
