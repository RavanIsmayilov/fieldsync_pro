import 'package:fieldsync_pro/core/location/location_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

final Provider<LocationService> locationServiceProvider = Provider<LocationService>((ref) => const LocationService());

final FutureProvider<Position?> currentPositionProvider = FutureProvider<Position?>((ref) {
  return ref.watch(locationServiceProvider).getCurrentPosition();
});
