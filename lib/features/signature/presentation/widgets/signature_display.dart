import 'dart:io';

import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/utilities/date_formatting.dart';
import 'package:fieldsync_pro/features/signature/application/signature_providers.dart';
import 'package:fieldsync_pro/features/signature/domain/entities/work_order_signature.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignatureDisplay extends ConsumerWidget {
  const SignatureDisplay({required this.workOrderId, required this.onCapture, super.key, this.required = false});

  final String workOrderId;
  final VoidCallback onCapture;
  final bool required;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<WorkOrderSignature?> signatureAsync = ref.watch(signatureForWorkOrderProvider(workOrderId));
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return signatureAsync.when(
      data: (signature) {
        if (signature == null) {
          return OutlinedButton.icon(
            onPressed: onCapture,
            icon: const Icon(Icons.draw_outlined),
            label: Text(required ? 'Capture required signature' : 'Capture signature'),
          );
        }
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outline),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: Container(
                  color: Colors.white,
                  height: 120,
                  width: double.infinity,
                  child: signature.localFilePath.isNotEmpty
                      ? Image.file(File(signature.localFilePath), fit: BoxFit.contain)
                      : const Center(child: Icon(Icons.draw_outlined, color: Colors.black26, size: 32)),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('Signed by ${signature.signerName}', style: Theme.of(context).textTheme.titleSmall),
              Text(
                DateFormatting.dateTime(signature.signedAt, 'en'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurface.withValues(alpha: 0.6)),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Text('Could not load signature: $error'),
    );
  }
}
