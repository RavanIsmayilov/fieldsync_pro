import 'package:fieldsync_pro/core/enums/domain_enums.dart';

class ConflictResolutionPolicy {
  const ConflictResolutionPolicy._();

  static const Set<String> dispatcherFields = {
    'status',
    'priority',
    'assignedTechnicianId',
    'scheduledStart',
    'scheduledEnd',
  };

  static const Set<String> technicianContentFields = {
    'notes',
    'text',
    'value',
    'completed',
    'caption',
    'duration',
    'startedAt',
    'endedAt',
    'signerName',
    'consentConfirmed',
  };

  static ConflictFieldStrategy strategyFor({
    required String fieldName,
    required bool touchedByBothSides,
    ConflictFieldStrategy? workOrderOverride,
  }) {
    if (touchedByBothSides) {
      return ConflictFieldStrategy.manualMerge;
    }
    if (workOrderOverride != null) {
      return workOrderOverride;
    }
    if (dispatcherFields.contains(fieldName)) {
      return ConflictFieldStrategy.serverWins;
    }
    if (technicianContentFields.contains(fieldName)) {
      return ConflictFieldStrategy.localWins;
    }
    return ConflictFieldStrategy.serverWins;
  }
}
