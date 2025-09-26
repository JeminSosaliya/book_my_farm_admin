import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static Future<void> requestPermissions(BuildContext context) async {
    Map<Permission, PermissionStatus> statuses =
        await [
          Permission.location,
          Permission.camera,
          Permission.storage,
          Permission.phone,
          Permission.notification,
        ].request();

    bool hasAllPermissions = true;
    String deniedPermissions = '';

    statuses.forEach((permission, status) {
      if (!status.isGranted) {
        hasAllPermissions = false;
        deniedPermissions += '\n• ${permission.toString().split('.').last}';
      }
    });

    if (!hasAllPermissions && context.mounted) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Row(
              children: [
                Icon(Icons.warning, color: Theme.of(context).colorScheme.error),
                const SizedBox(width: 8),
                const Text('Permissions Required'),
              ],
            ),
            content: Text(
              'The following permissions are required for the app to function properly:$deniedPermissions\n\nPlease grant these permissions in your device settings.',
            ),
            actions: <Widget>[
              TextButton(
                child: const Text('Cancel'),
                onPressed: () => Navigator.of(context).pop(),
              ),
              TextButton(
                child: const Text('Open Settings'),
                onPressed: () {
                  openAppSettings();
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    }
  }
}
