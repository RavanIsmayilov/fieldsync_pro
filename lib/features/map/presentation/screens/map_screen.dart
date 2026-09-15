import 'package:fieldsync_pro/core/location/location_providers.dart';
import 'package:fieldsync_pro/core/location/location_service.dart';
import 'package:fieldsync_pro/core/permissions/app_permission.dart';
import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/widgets/permission_explanation_sheet.dart';
import 'package:fieldsync_pro/features/map/presentation/widgets/map_work_order_detail_sheet.dart';
import 'package:fieldsync_pro/features/map/presentation/widgets/work_order_map_marker.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_providers.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart' as latlng;

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();
  String? _selectedWorkOrderId;

  static const latlng.LatLng _defaultCenter = latlng.LatLng(40.7128, -74.0060);

  Future<void> _centerOnCurrentLocation() async {
    final LocationService locationService = ref.read(locationServiceProvider);
    final permissionState = await locationService.checkPermission();

    if (permissionState == LocationPermissionState.denied) {
      final bool proceed = await showPermissionExplanationSheet(context, AppPermission.location);
      if (!proceed) {
        return;
      }
      await locationService.requestPermission();
    } else if (permissionState == LocationPermissionState.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission is disabled. Enable it in Settings.')),
        );
      }
      return;
    }

    ref.invalidate(currentPositionProvider);
    final position = await ref.read(currentPositionProvider.future);
    if (position != null) {
      _mapController.move(latlng.LatLng(position.latitude, position.longitude), 14);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<WorkOrder> workOrders = (ref.watch(allWorkOrdersProvider).valueOrNull ?? const [])
        .where((w) => w.latitude != null && w.longitude != null)
        .toList();
    final bool isOnline = ref.watch(connectivityStatusProvider).valueOrNull ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Map')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: workOrders.isNotEmpty
                  ? latlng.LatLng(workOrders.first.latitude!, workOrders.first.longitude!)
                  : _defaultCenter,
              initialZoom: 12,
              onTap: (_, __) => setState(() => _selectedWorkOrderId = null),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.fieldsync.fieldsync_pro',
              ),
              MarkerLayer(
                markers: [
                  for (final workOrder in workOrders)
                    Marker(
                      point: latlng.LatLng(workOrder.latitude!, workOrder.longitude!),
                      width: 44,
                      height: 44,
                      child: WorkOrderMapMarker(
                        workOrder: workOrder,
                        isSelected: _selectedWorkOrderId == workOrder.id,
                        onTap: () => _showDetail(workOrder),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (!isOnline)
            Positioned(
              top: AppSpacing.md,
              left: AppSpacing.md,
              right: AppSpacing.md,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.amberWarning.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: const Text(
                  'You are offline. Map tiles outside the cached area may not load.',
                  style: TextStyle(color: AppColors.navy900, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          Positioned(
            bottom: AppSpacing.lg,
            right: AppSpacing.lg,
            child: FloatingActionButton(
              onPressed: _centerOnCurrentLocation,
              tooltip: 'My location',
              child: const Icon(Icons.my_location),
            ),
          ),
        ],
      ),
    );
  }

  void _showDetail(WorkOrder workOrder) {
    setState(() => _selectedWorkOrderId = workOrder.id);
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (context) => MapWorkOrderDetailSheet(
        workOrder: workOrder,
        onOpenDetail: () {
          Navigator.of(context).pop();
          context.push('/work-orders/${workOrder.id}');
        },
      ),
    ).whenComplete(() {
      if (mounted) {
        setState(() => _selectedWorkOrderId = null);
      }
    });
  }
}
