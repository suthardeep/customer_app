import 'dart:developer';
import 'package:flutter_upi_india/flutter_upi_india.dart';
import 'package:flutter/widgets.dart';

/// Model for UPI App information
class UpiAppInfo {
  final ApplicationMeta appMeta; // Store original ApplicationMeta
  final String appName;
  final Widget Function(double) iconBuilder; // Icon builder function

  UpiAppInfo({required this.appMeta, required this.appName, required this.iconBuilder});

  /// Get package name or identifier
  String get packageName => appName.toLowerCase().replaceAll(' ', '_');

  /// Get app instance for payment
  UpiApplication get application => appMeta.upiApplication;

  @override
  String toString() => 'UpiAppInfo(name: $appName)';
}

/// Service for discovering installed UPI applications
class UpiDiscoveryService {
  static final UpiDiscoveryService _instance = UpiDiscoveryService._internal();
  factory UpiDiscoveryService() => _instance;
  UpiDiscoveryService._internal();

  List<UpiAppInfo>? _cachedApps;

  /// Get list of installed UPI apps on device
  Future<List<UpiAppInfo>> getInstalledApps() async {
    // Return cached if available
    if (_cachedApps != null && _cachedApps!.isNotEmpty) {
      return _cachedApps!;
    }

    try {
      log('Discovering installed UPI apps...');

      // Get list of installed UPI apps using correct API
      final List<ApplicationMeta> apps = await UpiPay.getInstalledUpiApplications();

      if (apps.isEmpty) {
        log('No UPI apps found on device');
        return [];
      }

      // Convert to our model
      _cachedApps = apps.map((appMeta) {
        final appName = appMeta.upiApplication.getAppName();

        return UpiAppInfo(
          appMeta: appMeta,
          appName: appName,
          iconBuilder: (size) => appMeta.iconImage(size),
        );
      }).toList();

      log(
        'Found ${_cachedApps!.length} UPI apps: ${_cachedApps!.map((a) => a.appName).join(", ")}',
      );

      return _cachedApps!;
    } catch (e) {
      log('Error discovering UPI apps: $e');
      return [];
    }
  }

  /// Check if a specific UPI app is installed by name
  Future<bool> isAppInstalled(String appName) async {
    final apps = await getInstalledApps();
    return apps.any((app) => app.appName.toLowerCase().contains(appName.toLowerCase()));
  }

  /// Get specific app info by name
  Future<UpiAppInfo?> getAppByName(String appName) async {
    final apps = await getInstalledApps();
    try {
      return apps.firstWhere(
        (app) => app.appName.toLowerCase().contains(appName.toLowerCase()),
      );
    } catch (e) {
      return null;
    }
  }

  /// Clear cached apps (force refresh)
  void clearCache() {
    _cachedApps = null;
    log('UPI apps cache cleared');
  }
}
