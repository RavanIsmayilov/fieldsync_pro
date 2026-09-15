import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/time_entry.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order_note.dart';

extension WorkOrderMapper on WorkOrderEntity {
  WorkOrder toDomain() => WorkOrder(
        id: id,
        referenceNumber: referenceNumber,
        title: title,
        description: description,
        customerId: customerId,
        assignedTechnicianId: assignedTechnicianId,
        priority: priority,
        status: status,
        scheduledStart: scheduledStart,
        scheduledEnd: scheduledEnd,
        estimatedDurationMinutes: estimatedDurationMinutes,
        siteAddress: siteAddress,
        signatureRequired: signatureRequired,
        createdAt: createdAt,
        lastModifiedAt: lastModifiedAt,
        syncStatus: syncStatus,
        latitude: latitude,
        longitude: longitude,
        completedAt: completedAt,
        lastSyncedAt: lastSyncedAt,
        conflictStrategyOverride:
            conflictStrategyOverride != null ? ConflictFieldStrategy.values.byName(conflictStrategyOverride!) : null,
      );
}

extension TimeEntryMapper on TimeEntryEntity {
  TimeEntry toDomain() => TimeEntry(id: id, workOrderId: workOrderId, type: type, startedAt: startedAt, endedAt: endedAt);
}

extension WorkOrderNoteMapper on WorkOrderNoteEntity {
  WorkOrderNote toDomain() => WorkOrderNote(
        id: id,
        workOrderId: workOrderId,
        authorId: authorId,
        authorName: authorName,
        text: noteText,
        createdAt: createdAt,
        syncStatus: syncStatus,
      );
}
