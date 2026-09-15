import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.pendingCount, super.key});

  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Material(
      color: AppColors.amberWarning.withValues(alpha: 0.16),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Row(
            children: [
              const Icon(Icons.cloud_off_outlined, size: 18, color: AppColors.amberDark),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  pendingCount > 0
                      ? 'You are offline. $pendingCount ${pendingCount == 1 ? 'change' : 'changes'} will sync automatically.'
                      : 'You are offline. Changes are saved locally.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.brightness == Brightness.dark ? AppColors.amberWarning : AppColors.amberDark,
                        fontWeight: FontWeight.w600,
                      ),
                  semanticsLabel:
                      'Offline. $pendingCount changes pending synchronization.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
