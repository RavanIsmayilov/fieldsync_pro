import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'time_entry.freezed.dart';

@freezed
abstract class TimeEntry with _$TimeEntry {
  const factory TimeEntry({
    required String id,
    required String workOrderId,
    required TimeEntryType type,
    required DateTime startedAt,
    DateTime? endedAt,
  }) = _TimeEntry;

  const TimeEntry._();

  bool get isActive => endedAt == null;

  Duration get duration => (endedAt ?? DateTime.now()).difference(startedAt);
}
