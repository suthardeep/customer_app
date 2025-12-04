import 'platform.dart';
import 'device.dart';

class ProfileResponse {
  final String id;
  final String phone;
  final List<Platform> platforms;
  final List<Device> devices;

  ProfileResponse({
    required this.id,
    required this.phone,
    required this.platforms,
    required this.devices,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      id: json['id'] as String,
      phone: json['phone'] as String,
      platforms: (json['platforms'] as List<dynamic>?)
              ?.map((e) => Platform.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      devices: (json['devices'] as List<dynamic>?)
              ?.map((e) => Device.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'platforms': platforms.map((p) => p.toJson()).toList(),
      'devices': devices.map((d) => d.toJson()).toList(),
    };
  }
}

