import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'work_order_note.freezed.dart';

@freezed
abstract class WorkOrderNote with _$WorkOrderNote {
  const factory WorkOrderNote({
    required String id,
    required String workOrderId,
    required String authorId,
    required String authorName,
    required String text,
    required DateTime createdAt,
    required SyncStatus syncStatus,
  }) = _WorkOrderNote;
}
