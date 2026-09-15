import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class SyncBadge extends StatelessWidget {
  const SyncBadge({required this.status, super.key, this.size = 16});

  final SyncStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon, String label) = switch (status) {
      SyncStatus.pending => (AppColors.syncPending, Icons.cloud_upload_outlined, 'Pending sync'),
      SyncStatus.syncing => (AppColors.syncInProgress, Icons.sync, 'Syncing'),
      SyncStatus.synced => (AppColors.syncSynced, Icons.cloud_done_outlined, 'Synced'),
      SyncStatus.failed => (AppColors.syncFailed, Icons.cloud_off_outlined, 'Sync failed'),
      SyncStatus.conflict => (AppColors.syncConflict, Icons.warning_amber_outlined, 'Sync conflict'),
    };

    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        child: Icon(icon, size: size, color: color),
      ),
    );
  }
}
