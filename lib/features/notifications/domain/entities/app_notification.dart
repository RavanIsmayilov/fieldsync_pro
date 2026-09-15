enum NotificationSeverity { info, warning, urgent }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.severity,
    required this.timestamp,
    this.route,
  });

  final String id;
  final String title;
  final String message;
  final NotificationSeverity severity;
  final DateTime timestamp;
  final String? route;
}
