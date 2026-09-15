import 'dart:async';

import 'package:collection/collection.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/utilities/date_formatting.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_providers.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/time_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TimeTrackingSection extends ConsumerStatefulWidget {
  const TimeTrackingSection({required this.workOrderId, super.key});

  final String workOrderId;

  @override
  ConsumerState<TimeTrackingSection> createState() => _TimeTrackingSectionState();
}

class _TimeTrackingSectionState extends ConsumerState<TimeTrackingSection> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _start(TimeEntryType type) async {
    final result = await ref.read(timeEntryRepositoryProvider).startEntry(widget.workOrderId, type);
    if (!mounted) {
      return;
    }
    result.fold((_) {}, (failure) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.userMessage)));
    });
  }

  Future<void> _stop() async {
    final result = await ref.read(timeEntryRepositoryProvider).stopActiveEntry(widget.workOrderId);
    if (!mounted) {
      return;
    }
    result.fold((_) {}, (failure) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.userMessage)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<TimeEntry>> entriesAsync = ref.watch(timeEntryProviderFor(widget.workOrderId));
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return entriesAsync.when(
      data: (entries) {
        final TimeEntry? active = entries.where((e) => e.isActive).firstOrNull;
        final Duration total = entries.fold(Duration.zero, (sum, e) => sum + e.duration);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timer_outlined, color: scheme.onSurface.withValues(alpha: 0.6)),
                const SizedBox(width: AppSpacing.sm),
                Text('Total time: ${DateFormatting.duration(total)}', style: Theme.of(context).textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (active != null)
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.bluePrimary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.fiber_manual_record, color: AppColors.bluePrimary, size: 14),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text('${_label(active.type)} in progress · ${DateFormatting.duration(active.duration)}'),
                    ),
                    TextButton(onPressed: _stop, child: const Text('Stop')),
                  ],
                ),
              )
            else
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _start(TimeEntryType.travel),
                    icon: const Icon(Icons.directions_car_outlined),
                    label: const Text('Travel'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _start(TimeEntryType.work),
                    icon: const Icon(Icons.build_outlined),
                    label: const Text('Work'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _start(TimeEntryType.breakTime),
                    icon: const Icon(Icons.free_breakfast_outlined),
                    label: const Text('Break'),
                  ),
                ],
              ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Text('Could not load time entries: $error'),
    );
  }

  String _label(TimeEntryType type) => switch (type) {
        TimeEntryType.travel => 'Travel',
        TimeEntryType.work => 'Work',
        TimeEntryType.breakTime => 'Break',
      };
}
