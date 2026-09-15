import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/utilities/date_formatting.dart';
import 'package:fieldsync_pro/core/widgets/error_state.dart';
import 'package:fieldsync_pro/core/widgets/priority_badge.dart';
import 'package:fieldsync_pro/core/widgets/section_header.dart';
import 'package:fieldsync_pro/core/widgets/status_badge.dart';
import 'package:fieldsync_pro/core/widgets/sync_badge.dart';
import 'package:fieldsync_pro/features/checklists/presentation/widgets/checklist_section.dart';
import 'package:fieldsync_pro/features/customers/application/customer_providers.dart';
import 'package:fieldsync_pro/features/customers/domain/entities/customer.dart';
import 'package:fieldsync_pro/features/customers/presentation/widgets/customer_info_card.dart';
import 'package:fieldsync_pro/features/evidence/presentation/widgets/evidence_capture_sheet.dart';
import 'package:fieldsync_pro/features/evidence/presentation/widgets/evidence_gallery.dart';
import 'package:fieldsync_pro/features/signature/presentation/widgets/signature_display.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_providers.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:fieldsync_pro/features/work_orders/presentation/widgets/conflict_strategy_selector.dart';
import 'package:fieldsync_pro/features/work_orders/presentation/widgets/notes_section.dart';
import 'package:fieldsync_pro/features/work_orders/presentation/widgets/time_tracking_section.dart';
import 'package:fieldsync_pro/features/work_orders/presentation/widgets/work_order_action_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

class WorkOrderDetailScreen extends ConsumerWidget {
  const WorkOrderDetailScreen({required this.workOrderId, super.key});

  final String workOrderId;

  Future<void> _share(WorkOrder workOrder) async {
    final String locale = 'en';
    final String summary = '${workOrder.referenceNumber} - ${workOrder.title}\n'
        '${workOrder.siteAddress}\n'
        'Scheduled ${DateFormatting.dateTime(workOrder.scheduledStart, locale)}\n'
        'Status: ${workOrder.status.name}';
    await Share.share(summary, subject: workOrder.referenceNumber);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<WorkOrder?> workOrderAsync = ref.watch(workOrderByIdProvider(workOrderId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Work order'),
        actions: [
          workOrderAsync.maybeWhen(
            data: (workOrder) => workOrder != null
                ? IconButton(
                    icon: const Icon(Icons.share_outlined),
                    tooltip: 'Share',
                    onPressed: () => _share(workOrder),
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: workOrderAsync.when(
        data: (workOrder) {
          if (workOrder == null) {
            return const ErrorState(message: 'This work order could not be found.');
          }
          return _WorkOrderDetailBody(workOrder: workOrder);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => ErrorState(message: error.toString()),
      ),
    );
  }
}

class _WorkOrderDetailBody extends ConsumerWidget {
  const _WorkOrderDetailBody({required this.workOrder});

  final WorkOrder workOrder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Customer?> customerAsync = ref.watch(customerByIdProvider(workOrder.customerId));
    final String locale = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        workOrder.title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    SyncBadge(status: workOrder.syncStatus, size: 20),
                  ],
                ),
                Text(
                  workOrder.referenceNumber,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurface.withValues(alpha: 0.55)),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    PriorityBadge(priority: workOrder.priority),
                    StatusBadge(status: workOrder.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: 'Customer',
                  trailing: TextButton(
                    onPressed: () => context.push('/customers/${workOrder.customerId}'),
                    child: const Text('View'),
                  ),
                ),
                customerAsync.when(
                  data: (customer) => customer != null
                      ? CustomerInfoCard(customer: customer)
                      : const Text('Customer information unavailable offline.'),
                  loading: () => const LinearProgressIndicator(),
                  error: (error, stackTrace) => Text('Could not load customer: $error'),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Schedule'),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 18, color: scheme.onSurface.withValues(alpha: 0.6)),
                    const SizedBox(width: AppSpacing.sm),
                    Text(DateFormatting.weekdayDate(workOrder.scheduledStart, locale)),
                    const SizedBox(width: AppSpacing.md),
                    Icon(Icons.schedule_outlined, size: 18, color: scheme.onSurface.withValues(alpha: 0.6)),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${DateFormatting.time(workOrder.scheduledStart, locale)} - ${DateFormatting.time(workOrder.scheduledEnd, locale)}',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Description'),
                Text(workOrder.description),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Checklist'),
                ChecklistSection(
                  workOrderId: workOrder.id,
                  onCapturePhoto: (item) => showEvidenceCaptureSheet(context, workOrder.id),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Evidence'),
                EvidenceGallery(workOrderId: workOrder.id),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Time tracking'),
                TimeTrackingSection(workOrderId: workOrder.id),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Customer signature'),
                SignatureDisplay(
                  workOrderId: workOrder.id,
                  required: workOrder.signatureRequired,
                  onCapture: () => context.push('/work-orders/${workOrder.id}/signature'),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Notes'),
                NotesSection(workOrderId: workOrder.id),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Sync & conflicts'),
                ConflictStrategySelector(workOrder: workOrder),
              ],
            ),
          ),
        ),
        WorkOrderActionPanel(workOrder: workOrder),
      ],
    );
  }
}
