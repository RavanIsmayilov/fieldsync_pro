import 'package:fieldsync_pro/core/enums/domain_enums.dart';

class InvalidTransitionException implements Exception {
  const InvalidTransitionException(this.message);

  final String message;

  @override
  String toString() => message;
}

class WorkOrderStateMachine {
  const WorkOrderStateMachine._();

  static const Map<WorkOrderStatus, Set<WorkOrderStatus>> _allowedTransitions = {
    WorkOrderStatus.assigned: {WorkOrderStatus.travelling, WorkOrderStatus.cancelled},
    WorkOrderStatus.travelling: {WorkOrderStatus.arrived, WorkOrderStatus.paused},
    WorkOrderStatus.arrived: {WorkOrderStatus.inProgress},
    WorkOrderStatus.paused: {WorkOrderStatus.travelling, WorkOrderStatus.inProgress},
    WorkOrderStatus.inProgress: {WorkOrderStatus.paused, WorkOrderStatus.completed},
    WorkOrderStatus.completed: {},
    WorkOrderStatus.cancelled: {},
  };

  static bool canTransition(WorkOrderStatus from, WorkOrderStatus to) =>
      _allowedTransitions[from]?.contains(to) ?? false;

  static Set<WorkOrderStatus> allowedNextStates(WorkOrderStatus from) => _allowedTransitions[from] ?? const {};

  static void validateTransition(WorkOrderStatus from, WorkOrderStatus to) {
    if (!canTransition(from, to)) {
      throw InvalidTransitionException(
        'Cannot move a work order from ${_label(from)} to ${_label(to)}.',
      );
    }
  }

  static String _label(WorkOrderStatus status) => switch (status) {
        WorkOrderStatus.assigned => 'Assigned',
        WorkOrderStatus.travelling => 'Travelling',
        WorkOrderStatus.arrived => 'Arrived',
        WorkOrderStatus.inProgress => 'In progress',
        WorkOrderStatus.paused => 'Paused',
        WorkOrderStatus.completed => 'Completed',
        WorkOrderStatus.cancelled => 'Cancelled',
      };
}
