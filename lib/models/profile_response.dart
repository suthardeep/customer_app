import 'platform.dart';
import 'device.dart';

class ProfileResponse {
  final String id;
  final String phone;
  final List<Platform> platforms;
  final List<Device> devices;
  final String? hashToken;

  ProfileResponse({
    required this.id,
    required this.phone,
    required this.platforms,
    required this.devices,
    this.hashToken,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    try {
      // Handle both aavakUserId (from API) and id
      final userId = (json['aavakUserId'] ?? json['id'] ?? '') as String;
      final phone = (json['phone'] ?? '') as String;

      // Handle platforms - can be array of strings or array of Platform objects
      List<Platform> platformsList = [];
      if (json['platforms'] != null) {
        final platformsData = json['platforms'];
        if (platformsData is List) {
          platformsList = platformsData.map((e) {
            if (e is String) {
              // If it's a string, create a Platform object with default role
              return Platform(platform: e, role: 'user');
            } else if (e is Map<String, dynamic>) {
              // If it's already a Platform object
              return Platform.fromJson(e);
            }
            return Platform(platform: e.toString(), role: 'user');
          }).toList();
        }
      }

      // Handle devices - may not exist in response
      List<Device> devicesList = [];
      if (json['devices'] != null) {
        final devicesData = json['devices'];
        if (devicesData is List) {
          devicesList = devicesData
              .map((e) => Device.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      // Handle hashToken - may exist in profile response
      final hashToken = (json['hashToken'] ?? '') as String;
      final hashTokenValue = hashToken.isNotEmpty ? hashToken : null;

      return ProfileResponse(
        id: userId,
        phone: phone,
        platforms: platformsList,
        devices: devicesList,
        hashToken: hashTokenValue,
      );
    } catch (e) {
      throw Exception('Failed to parse ProfileResponse: $e. JSON: $json');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'platforms': platforms.map((p) => p.toJson()).toList(),
      'devices': devices.map((d) => d.toJson()).toList(),
      if (hashToken != null) 'hashToken': hashToken,
    };
  }
}
