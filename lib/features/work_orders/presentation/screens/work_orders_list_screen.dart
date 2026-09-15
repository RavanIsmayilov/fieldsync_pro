import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/widgets/empty_state.dart';
import 'package:fieldsync_pro/core/widgets/loading_skeleton.dart';
import 'package:fieldsync_pro/core/widgets/search_filter_bar.dart';
import 'package:fieldsync_pro/features/work_orders/application/filtered_work_orders_provider.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_filter_controller.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_providers.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:fieldsync_pro/features/work_orders/presentation/widgets/work_order_card.dart';
import 'package:fieldsync_pro/features/work_orders/presentation/widgets/work_order_filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class WorkOrdersListScreen extends ConsumerStatefulWidget {
  const WorkOrdersListScreen({super.key});

  @override
  ConsumerState<WorkOrdersListScreen> createState() => _WorkOrdersListScreenState();
}

class _WorkOrdersListScreenState extends ConsumerState<WorkOrdersListScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 3, vsync: this);
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isLoading = ref.watch(allWorkOrdersProvider).isLoading;
    final GroupedWorkOrders grouped = ref.watch(filteredWorkOrdersProvider);
    final bool hasFilters = ref.watch(workOrderFilterControllerProvider).statuses.isNotEmpty ||
        ref.watch(workOrderFilterControllerProvider).priorities.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Work Orders'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Today (${grouped.today.length})'),
            Tab(text: 'Upcoming (${grouped.upcoming.length})'),
            Tab(text: 'Completed (${grouped.completed.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          SearchFilterBar(
            controller: _searchController,
            hintText: 'Search work orders',
            onChanged: (value) => ref.read(workOrderFilterControllerProvider.notifier).setQuery(value),
            trailingActions: [
              IconButton(
                onPressed: () => showWorkOrderFilterSheet(context),
                icon: Badge(
                  isLabelVisible: hasFilters,
                  child: const Icon(Icons.tune),
                ),
                tooltip: 'Filters',
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _WorkOrderListView(orders: grouped.today, isLoading: isLoading, emptyMessage: 'No work orders scheduled for today.'),
                _WorkOrderListView(orders: grouped.upcoming, isLoading: isLoading, emptyMessage: 'No upcoming work orders.'),
                _WorkOrderListView(orders: grouped.completed, isLoading: isLoading, emptyMessage: 'No completed work orders yet.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkOrderListView extends ConsumerWidget {
  const _WorkOrderListView({required this.orders, required this.isLoading, required this.emptyMessage});

  final List<WorkOrder> orders;
  final bool isLoading;
  final String emptyMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isLoading) {
      return ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: 4,
        itemBuilder: (context, index) => const WorkOrderCardSkeleton(),
      );
    }

    if (orders.isEmpty) {
      return const EmptyState(
        icon: Icons.assignment_outlined,
        title: 'Nothing here',
        message: 'Work orders will show up here once they are assigned or synced.',
      );
    }

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(allWorkOrdersProvider),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final WorkOrder order = orders[index];
          return WorkOrderCard(workOrder: order, onTap: () => context.push('/work-orders/${order.id}'));
        },
      ),
    );
  }
}
