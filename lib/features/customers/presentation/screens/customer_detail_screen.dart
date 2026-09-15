import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/widgets/error_state.dart';
import 'package:fieldsync_pro/features/customers/application/customer_providers.dart';
import 'package:fieldsync_pro/features/customers/domain/entities/customer.dart';
import 'package:fieldsync_pro/features/customers/presentation/widgets/customer_info_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart' as latlng;

class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({required this.customerId, super.key});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Customer?> customerAsync = ref.watch(customerByIdProvider(customerId));

    return Scaffold(
      appBar: AppBar(title: const Text('Customer')),
      body: customerAsync.when(
        data: (customer) {
          if (customer == null) {
            return const ErrorState(message: 'Customer not found.');
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomerInfoCard(customer: customer),
                if (customer.latitude != null && customer.longitude != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    child: SizedBox(
                      height: 220,
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: latlng.LatLng(customer.latitude!, customer.longitude!),
                          initialZoom: 14,
                          interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.fieldsync.fieldsync_pro',
                          ),
                          MarkerLayer(markers: [
                            Marker(
                              point: latlng.LatLng(customer.latitude!, customer.longitude!),
                              width: 40,
                              height: 40,
                              child: const Icon(Icons.location_on, color: Colors.red, size: 36),
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => ErrorState(message: error.toString()),
      ),
    );
  }
}
