import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/time_entry.dart';

abstract class TimeEntryRepository {
  Stream<List<TimeEntry>> watchForWorkOrder(String workOrderId);

  Future<Result<void>> startEntry(String workOrderId, TimeEntryType type);

  Future<Result<void>> stopActiveEntry(String workOrderId);
}
