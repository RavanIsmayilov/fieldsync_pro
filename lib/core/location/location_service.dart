import 'package:geolocator/geolocator.dart';

enum LocationPermissionState { granted, denied, deniedForever, serviceDisabled }

class LocationService {
  const LocationService();

  Future<LocationPermissionState> checkPermission() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationPermissionState.serviceDisabled;
    }
    final LocationPermission permission = await Geolocator.checkPermission();
    return _map(permission);
  }

  Future<LocationPermissionState> requestPermission() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationPermissionState.serviceDisabled;
    }
    final LocationPermission permission = await Geolocator.requestPermission();
    return _map(permission);
  }

  LocationPermissionState _map(LocationPermission permission) {
    switch (permission) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return LocationPermissionState.granted;
      case LocationPermission.deniedForever:
        return LocationPermissionState.deniedForever;
      case LocationPermission.denied:
      case LocationPermission.unableToDetermine:
        return LocationPermissionState.denied;
    }
  }

  Future<Position?> getCurrentPosition() async {
    final LocationPermissionState state = await checkPermission();
    if (state != LocationPermissionState.granted) {
      return null;
    }
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 10)),
      );
    } catch (_) {
      return null;
    }
  }

  double distanceMeters(double lat1, double lon1, double lat2, double lon2) =>
      Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
}
