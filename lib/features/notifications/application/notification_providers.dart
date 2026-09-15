import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/features/notifications/domain/entities/app_notification.dart';
import 'package:fieldsync_pro/features/sync_center/application/sync_center_providers.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_providers.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<List<AppNotification>> notificationsProvider = Provider<List<AppNotification>>((ref) {
  final List<WorkOrder> workOrders = ref.watch(allWorkOrdersProvider).valueOrNull ?? const [];
  final int failedCount = ref.watch(failedOperationsProvider).valueOrNull?.length ?? 0;
  final int conflictCount = ref.watch(unresolvedConflictsProvider).valueOrNull?.length ?? 0;

  final List<AppNotification> notifications = [];

  for (final workOrder in workOrders) {
    if (workOrder.priority == WorkOrderPriority.urgent && workOrder.isActive) {
      notifications.add(
        AppNotification(
          id: 'urgent-${workOrder.id}',
          title: 'Urgent work order assigned',
          message: '${workOrder.title} at ${workOrder.siteAddress} needs attention.',
          severity: NotificationSeverity.urgent,
          timestamp: workOrder.lastModifiedAt,
          route: '/work-orders/${workOrder.id}',
        ),
      );
    }
    if (workOrder.isOverdue) {
      notifications.add(
        AppNotification(
          id: 'overdue-${workOrder.id}',
          title: 'Work order overdue',
          message: '${workOrder.title} was scheduled to finish already.',
          severity: NotificationSeverity.warning,
          timestamp: workOrder.scheduledEnd,
          route: '/work-orders/${workOrder.id}',
        ),
      );
    }
  }

  if (failedCount > 0) {
    notifications.add(
      AppNotification(
        id: 'sync-failed',
        title: 'Sync operations failed',
        message: '$failedCount change(s) failed to sync. Review them in Sync Center.',
        severity: NotificationSeverity.warning,
        timestamp: DateTime.now(),
        route: '/sync-center',
      ),
    );
  }

  if (conflictCount > 0) {
    notifications.add(
      AppNotification(
        id: 'sync-conflicts',
        title: 'Sync conflicts need review',
        message: '$conflictCount conflict(s) require your decision.',
        severity: NotificationSeverity.warning,
        timestamp: DateTime.now(),
        route: '/sync-center',
      ),
    );
  }

  notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  return notifications;
});

final NotifierProvider<ReadNotificationsController, Set<String>> readNotificationsProvider =
    NotifierProvider<ReadNotificationsController, Set<String>>(ReadNotificationsController.new);

class ReadNotificationsController extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void markRead(String id) => state = {...state, id};

  void markAllRead(Iterable<String> ids) => state = {...state, ...ids};
}
