import 'package:flutter/material.dart';

enum AppPermission { camera, photos, location, notifications, storage }

class PermissionRationale {
  const PermissionRationale({required this.title, required this.message, required this.icon});

  final String title;
  final String message;
  final IconData icon;
}

class PermissionRationales {
  const PermissionRationales._();

  static const Map<AppPermission, PermissionRationale> all = {
    AppPermission.camera: PermissionRationale(
      title: 'Camera access',
      message: 'FieldSync Pro uses your camera to capture evidence photos for work orders on site.',
      icon: Icons.camera_alt_outlined,
    ),
    AppPermission.photos: PermissionRationale(
      title: 'Photo library access',
      message: 'Allow access to your photos to attach existing images as work order evidence.',
      icon: Icons.photo_library_outlined,
    ),
    AppPermission.location: PermissionRationale(
      title: 'Location access',
      message: 'Location is used to show nearby work orders, record where evidence was captured, and provide navigation.',
      icon: Icons.location_on_outlined,
    ),
    AppPermission.notifications: PermissionRationale(
      title: 'Notifications',
      message: 'Get notified about new assignments, urgent work orders, and sync results.',
      icon: Icons.notifications_outlined,
    ),
    AppPermission.storage: PermissionRationale(
      title: 'File access',
      message: 'FieldSync Pro needs file access to attach documents to work orders.',
      icon: Icons.folder_outlined,
    ),
  };
}
