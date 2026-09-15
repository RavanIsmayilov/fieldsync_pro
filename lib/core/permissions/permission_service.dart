import 'package:fieldsync_pro/core/permissions/app_permission.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

enum PermissionRequestResult { granted, denied, permanentlyDenied }

class PermissionService {
  const PermissionService();

  ph.Permission _map(AppPermission permission) {
    switch (permission) {
      case AppPermission.camera:
        return ph.Permission.camera;
      case AppPermission.photos:
        return ph.Permission.photos;
      case AppPermission.location:
        return ph.Permission.locationWhenInUse;
      case AppPermission.notifications:
        return ph.Permission.notification;
      case AppPermission.storage:
        return ph.Permission.storage;
    }
  }

  Future<bool> isGranted(AppPermission permission) async => (await _map(permission).status).isGranted;

  Future<PermissionRequestResult> request(AppPermission permission) async {
    final ph.PermissionStatus status = await _map(permission).request();
    if (status.isGranted || status.isLimited) {
      return PermissionRequestResult.granted;
    }
    if (status.isPermanentlyDenied) {
      return PermissionRequestResult.permanentlyDenied;
    }
    return PermissionRequestResult.denied;
  }

  Future<bool> openSettings() => ph.openAppSettings();
}
