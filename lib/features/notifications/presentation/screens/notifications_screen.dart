import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/utilities/date_formatting.dart';
import 'package:fieldsync_pro/core/widgets/empty_state.dart';
import 'package:fieldsync_pro/features/notifications/application/notification_providers.dart';
import 'package:fieldsync_pro/features/notifications/domain/entities/app_notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<AppNotification> notifications = ref.watch(notificationsProvider);
    final Set<String> readIds = ref.watch(readNotificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (notifications.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(readNotificationsProvider.notifier).markAllRead(notifications.map((n) => n.id)),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_outlined,
              title: 'No notifications',
              message: 'You will see urgent jobs and sync issues here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: notifications.length,
              separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final AppNotification notification = notifications[index];
                final bool isRead = readIds.contains(notification.id);
                return Card(
                  color: isRead ? null : _severityColor(notification.severity).withValues(alpha: 0.06),
                  child: ListTile(
                    leading: Icon(_severityIcon(notification.severity), color: _severityColor(notification.severity)),
                    title: Text(notification.title, style: TextStyle(fontWeight: isRead ? FontWeight.w400 : FontWeight.w700)),
                    subtitle: Text(notification.message),
                    trailing: Text(
                      DateFormatting.relative(notification.timestamp, 'en'),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    onTap: () {
                      ref.read(readNotificationsProvider.notifier).markRead(notification.id);
                      if (notification.route != null) {
                        context.push(notification.route!);
                      }
                    },
                  ),
                );
              },
            ),
    );
  }

  IconData _severityIcon(NotificationSeverity severity) => switch (severity) {
        NotificationSeverity.info => Icons.info_outline,
        NotificationSeverity.warning => Icons.warning_amber_outlined,
        NotificationSeverity.urgent => Icons.priority_high,
      };

  Color _severityColor(NotificationSeverity severity) => switch (severity) {
        NotificationSeverity.info => AppColors.bluePrimary,
        NotificationSeverity.warning => AppColors.amberWarning,
        NotificationSeverity.urgent => AppColors.redUrgent,
      };
}
