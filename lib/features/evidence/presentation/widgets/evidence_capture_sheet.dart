import 'dart:io';

import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/location/location_providers.dart';
import 'package:fieldsync_pro/core/permissions/app_permission.dart';
import 'package:fieldsync_pro/core/permissions/permission_service.dart';
import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/widgets/permission_explanation_sheet.dart';
import 'package:fieldsync_pro/features/evidence/application/evidence_providers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

Future<void> showEvidenceCaptureSheet(BuildContext context, String workOrderId) async {
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (sheetContext) => _EvidenceSourceSheet(workOrderId: workOrderId),
  );
}

class _EvidenceSourceSheet extends ConsumerWidget {
  const _EvidenceSourceSheet({required this.workOrderId});

  final String workOrderId;

  Future<void> _pickFromCamera(BuildContext context, WidgetRef ref) async {
    final PermissionService permissionService = ref.read(permissionServiceProvider);
    if (!await permissionService.isGranted(AppPermission.camera)) {
      final bool proceed = await showPermissionExplanationSheet(context, AppPermission.camera);
      if (!proceed) {
        return;
      }
      final result = await permissionService.request(AppPermission.camera);
      if (result != PermissionRequestResult.granted) {
        return;
      }
    }
    final XFile? image = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 90);
    if (image != null && context.mounted) {
      await _openPreview(context, ref, image.path, EvidenceType.photo);
    }
  }

  Future<void> _pickFromGallery(BuildContext context, WidgetRef ref) async {
    final XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (image != null && context.mounted) {
      await _openPreview(context, ref, image.path, EvidenceType.photo);
    }
  }

  Future<void> _pickFile(BuildContext context, WidgetRef ref) async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'doc', 'docx'],
    );
    final String? path = result?.files.single.path;
    if (path != null && context.mounted) {
      await _openPreview(context, ref, path, EvidenceType.document);
    }
  }

  Future<void> _openPreview(BuildContext context, WidgetRef ref, String path, EvidenceType type) async {
    if (context.mounted) {
      Navigator.of(context).pop();
    }
    if (context.mounted) {
      await showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (context) => EvidencePreviewSheet(workOrderId: workOrderId, filePath: path, type: type),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add evidence', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take photo'),
              onTap: () => _pickFromCamera(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => _pickFromGallery(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.attach_file_outlined),
              title: const Text('Attach document'),
              onTap: () => _pickFile(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

class EvidencePreviewSheet extends ConsumerStatefulWidget {
  const EvidencePreviewSheet({required this.workOrderId, required this.filePath, required this.type, super.key});

  final String workOrderId;
  final String filePath;
  final EvidenceType type;

  @override
  ConsumerState<EvidencePreviewSheet> createState() => _EvidencePreviewSheetState();
}

class _EvidencePreviewSheetState extends ConsumerState<EvidencePreviewSheet> {
  final TextEditingController _captionController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final position = ref.read(currentPositionProvider).valueOrNull;
    final result = await ref.read(evidenceRepositoryProvider).addEvidence(
          workOrderId: widget.workOrderId,
          localFilePath: widget.filePath,
          type: widget.type,
          caption: _captionController.text.trim().isEmpty ? null : _captionController.text.trim(),
          latitude: position?.latitude,
          longitude: position?.longitude,
        );
    if (!mounted) {
      return;
    }
    setState(() => _isSaving = false);
    result.fold(
      (_) => Navigator.of(context).pop(),
      (failure) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.userMessage))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Preview evidence', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          if (widget.type == EvidenceType.photo)
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              child: Image.file(
                File(widget.filePath),
                height: 220,
                fit: BoxFit.cover,
              ),
            )
          else
            Container(
              height: 100,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).colorScheme.outline),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: const Icon(Icons.description_outlined, size: 40),
            ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _captionController,
            decoration: const InputDecoration(labelText: 'Caption (optional)'),
            maxLines: 2,
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Save evidence'),
          ),
        ],
      ),
    );
  }
}
