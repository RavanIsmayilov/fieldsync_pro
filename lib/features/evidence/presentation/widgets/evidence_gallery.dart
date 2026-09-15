import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/features/evidence/application/evidence_providers.dart';
import 'package:fieldsync_pro/features/evidence/domain/entities/evidence_item.dart';
import 'package:fieldsync_pro/features/evidence/presentation/widgets/evidence_capture_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _EvidenceImage extends StatelessWidget {
  const _EvidenceImage({required this.item, required this.fit});

  final EvidenceItem item;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (item.localFilePath.isNotEmpty) {
      return Image.file(File(item.localFilePath), fit: fit);
    }
    if (item.remoteUrl != null) {
      return CachedNetworkImage(imageUrl: item.remoteUrl!, fit: fit, placeholder: (context, url) => const Center(child: CircularProgressIndicator()));
    }
    return const Icon(Icons.image_not_supported_outlined);
  }
}

class EvidenceGallery extends ConsumerWidget {
  const EvidenceGallery({required this.workOrderId, super.key});

  final String workOrderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<EvidenceItem>> evidenceAsync = ref.watch(evidenceForWorkOrderProvider(workOrderId));

    return evidenceAsync.when(
      data: (items) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Text('No evidence captured yet.'),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisSpacing: AppSpacing.sm,
                ),
                itemBuilder: (context, index) => _EvidenceTile(item: items[index]),
              ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () => showEvidenceCaptureSheet(context, workOrderId),
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Add evidence'),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Text('Could not load evidence: $error'),
    );
  }
}

class _EvidenceTile extends ConsumerWidget {
  const _EvidenceTile({required this.item});

  final EvidenceItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        builder: (context) => _EvidenceDetailSheet(item: item),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: item.type == EvidenceType.photo
                ? _EvidenceImage(item: item, fit: BoxFit.cover)
                : Container(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    alignment: Alignment.center,
                    child: const Icon(Icons.description_outlined),
                  ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: _UploadStatusIcon(status: item.uploadStatus),
          ),
        ],
      ),
    );
  }
}

class _EvidenceDetailSheet extends ConsumerWidget {
  const _EvidenceDetailSheet({required this.item});

  final EvidenceItem item;

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove evidence'),
        content: const Text('This evidence will be permanently removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Remove')),
        ],
      ),
    );
    if ((confirmed ?? false) && context.mounted) {
      await ref.read(evidenceRepositoryProvider).remove(item.id);
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _editCaption(BuildContext context, WidgetRef ref) async {
    final TextEditingController controller = TextEditingController(text: item.caption ?? '');
    final String? result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit caption'),
        content: TextField(controller: controller, autofocus: true, maxLines: 2),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(controller.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (result != null) {
      await ref.read(evidenceRepositoryProvider).updateCaption(item.id, result);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: SizedBox(
              height: 240,
              child: item.type == EvidenceType.photo
                  ? _EvidenceImage(item: item, fit: BoxFit.contain)
                  : const Center(child: Icon(Icons.description_outlined, size: 64)),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          InkWell(
            onTap: () => _editCaption(context, ref),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.caption ?? 'Add a caption',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const Icon(Icons.edit_outlined, size: 16),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              _UploadStatusIcon(status: item.uploadStatus),
              const SizedBox(width: AppSpacing.sm),
              Text(_statusLabel(item.uploadStatus)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              if (item.uploadStatus == UploadStatus.failed)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => ref.read(evidenceRepositoryProvider).retryUpload(item.id),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry upload'),
                  ),
                ),
              if (item.uploadStatus == UploadStatus.failed) const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _remove(context, ref),
                  style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remove'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _statusLabel(UploadStatus status) => switch (status) {
        UploadStatus.notUploaded => 'Waiting to upload',
        UploadStatus.uploading => 'Uploading...',
        UploadStatus.uploaded => 'Uploaded',
        UploadStatus.failed => 'Upload failed',
      };
}

class _UploadStatusIcon extends StatelessWidget {
  const _UploadStatusIcon({required this.status});

  final UploadStatus status;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color) = switch (status) {
      UploadStatus.notUploaded => (Icons.schedule, AppColors.syncPending),
      UploadStatus.uploading => (Icons.upload, AppColors.syncInProgress),
      UploadStatus.uploaded => (Icons.check_circle, AppColors.syncSynced),
      UploadStatus.failed => (Icons.error, AppColors.syncFailed),
    };
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
      child: Icon(icon, size: 14, color: color),
    );
  }
}
