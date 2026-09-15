import 'package:fieldsync_pro/core/database/app_database.dart';
import 'dart:convert';

import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/features/checklists/domain/entities/checklist_item.dart';

extension ChecklistItemMapper on ChecklistItemEntity {
  ChecklistItem toDomain() => ChecklistItem(
        id: id,
        workOrderId: workOrderId,
        title: title,
        description: description,
        required: required,
        responseType: responseType,
        completed: completed,
        value: value,
        options: (jsonDecode(options) as List<dynamic>).cast<String>(),
        evidenceRequired: evidenceRequired,
        sortOrder: sortOrder,
        syncStatus: syncStatus,
      );
}
