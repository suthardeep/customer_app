import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'dart:developer';

/// Service to get app icons from installed applications
class AppIconService {
  static const MethodChannel _channel = MethodChannel('com.aavak.egs/app_icons');

  /// Get app icon as bytes for a given package name
  static Future<Uint8List?> getAppIcon(String packageName) async {
    try {
      final result = await _channel.invokeMethod<Uint8List>('getAppIcon', {
        'packageName': packageName,
      });
      return result;
    } catch (e) {
      log('Error getting app icon for $packageName: $e');
      return null;
    }
  }

  /// Get multiple app icons at once
  static Future<Map<String, Uint8List>> getAppIcons(List<String> packageNames) async {
    final icons = <String, Uint8List>{};

    for (final pkg in packageNames) {
      final icon = await getAppIcon(pkg);
      if (icon != null) {
        icons[pkg] = icon;
      }
    }

    return icons;
  }
}
