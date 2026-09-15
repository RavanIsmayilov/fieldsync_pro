import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class TimelineItem extends StatelessWidget {
  const TimelineItem({
    required this.title,
    required this.timeLabel,
    super.key,
    this.subtitle,
    this.icon = Icons.circle,
    this.color,
    this.isFirst = false,
    this.isLast = false,
  });

  final String title;
  final String? subtitle;
  final String timeLabel;
  final IconData icon;
  final Color? color;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color dotColor = color ?? scheme.primary;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 2,
                height: AppSpacing.sm,
                color: isFirst ? Colors.transparent : scheme.outline,
              ),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              Expanded(
                child: Container(
                  width: 2,
                  color: isLast ? Colors.transparent : scheme.outline,
                ),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(title, style: Theme.of(context).textTheme.titleSmall)),
                      Text(
                        timeLabel,
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(color: scheme.onSurface.withValues(alpha: 0.55)),
                      ),
                    ],
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: scheme.onSurface.withValues(alpha: 0.65)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
