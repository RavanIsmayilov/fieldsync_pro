import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:fieldsync_pro/core/database/daos/work_order_dao.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/sync/entity_adapters/entity_sync_adapter.dart';

class WorkOrderSyncAdapter implements EntitySyncAdapter {
  WorkOrderSyncAdapter(this._dao);

  final WorkOrderDao _dao;

  @override
  Future<Map<String, dynamic>?> getSnapshot(String entityId) async {
    final WorkOrderEntity? entity = await _dao.getById(entityId);
    if (entity == null) {
      return null;
    }
    return {
      'status': entity.status.name,
      'priority': entity.priority.name,
      'assignedTechnicianId': entity.assignedTechnicianId,
      'scheduledStart': entity.scheduledStart.toIso8601String(),
      'scheduledEnd': entity.scheduledEnd.toIso8601String(),
      'title': entity.title,
      'description': entity.description,
    };
  }

  @override
  Future<void> markSynced(String entityId, int serverRevision) => (_dao.update(_dao.workOrders)
        ..where((w) => w.id.equals(entityId)))
      .write(WorkOrdersCompanion(
        syncStatus: const Value(SyncStatus.synced),
        serverRevision: Value(serverRevision),
        lastSyncedAt: Value(DateTime.now()),
      ));

  @override
  Future<void> markConflict(String entityId) => (_dao.update(_dao.workOrders)..where((w) => w.id.equals(entityId)))
      .write(const WorkOrdersCompanion(syncStatus: Value(SyncStatus.conflict)));

  @override
  Future<void> applyResolvedFields(String entityId, Map<String, dynamic> resolvedFields, int newLocalRevision) async {
    WorkOrdersCompanion companion = WorkOrdersCompanion(
      localRevision: Value(newLocalRevision),
      syncStatus: const Value(SyncStatus.pending),
      lastModifiedAt: Value(DateTime.now()),
    );

    for (final MapEntry<String, dynamic> field in resolvedFields.entries) {
      switch (field.key) {
        case 'status':
          companion = companion.copyWith(
              status: Value(WorkOrderStatus.values.byName(field.value as String)));
        case 'priority':
          companion = companion.copyWith(
              priority: Value(WorkOrderPriority.values.byName(field.value as String)));
        case 'assignedTechnicianId':
          companion = companion.copyWith(assignedTechnicianId: Value(field.value as String));
        case 'scheduledStart':
          companion = companion.copyWith(scheduledStart: Value(DateTime.parse(field.value as String)));
        case 'scheduledEnd':
          companion = companion.copyWith(scheduledEnd: Value(DateTime.parse(field.value as String)));
        case 'title':
          companion = companion.copyWith(title: Value(field.value as String));
        case 'description':
          companion = companion.copyWith(description: Value(field.value as String));
      }
    }

    await (_dao.update(_dao.workOrders)..where((w) => w.id.equals(entityId))).write(companion);
  }
}
