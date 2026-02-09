import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationPermissionService {
  static const String _settingsShownKey = 'location_settings_shown';

  /// Call this when user taps "Enable Location"
  static Future<bool> handleLocationPermission(BuildContext context) async {
    final status = await Permission.locationWhenInUse.status;

    // ✅ Already granted
    if (status.isGranted) {
      return true;
    }

    // 🟡 First time / denied → ask ONCE
    if (status.isDenied) {
      final result = await Permission.locationWhenInUse.request();

      if (result.isGranted) {
        return true;
      }

      if (result.isPermanentlyDenied) {
        await _showSettingsDialogOnce(context);
      }

      return false;
    }

    // 🔴 Permanently denied → guide to settings (once)
    if (status.isPermanentlyDenied) {
      await _showSettingsDialogOnce(context);
      return false;
    }

    return false;
  }

  /// Settings info dialog – shown ONLY ONCE
  static Future<void> _showSettingsDialogOnce(
    BuildContext context,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final alreadyShown = prefs.getBool(_settingsShownKey) ?? false;

    if (alreadyShown) return; // 🚫 no repeat

    await prefs.setBool(_settingsShownKey, true);

    if (!context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        title: const Text("Location Access Needed"),
        content: const Text(
          "Location permission is required for this feature. "
          "You can enable it later from the Settings app.",
        ),
        actions: [
          // 🟢 Later button (SAFE)
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // just close
            },
            child: const Text("Later"),
          ),

          // 🟢 Open Settings (user initiated)
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }
}
