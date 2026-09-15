import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'checklist_item.freezed.dart';

@freezed
abstract class ChecklistItem with _$ChecklistItem {
  const factory ChecklistItem({
    required String id,
    required String workOrderId,
    required String title,
    required bool required,
    required ChecklistResponseType responseType,
    required bool completed,
    required bool evidenceRequired,
    required int sortOrder,
    required SyncStatus syncStatus,
    String? description,
    String? value,
    @Default(<String>[]) List<String> options,
  }) = _ChecklistItem;
}
