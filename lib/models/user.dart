import 'platform.dart';

class User {
  final String id;
  final String phone;
  final List<Platform> platforms;

  User({required this.id, required this.phone, required this.platforms});

  factory User.fromJson(Map<String, dynamic> json) {
    try {
      // Handle both aavakUserId (from API) and id
      final userId = (json['aavakUserId'] ?? json['id'] ?? '') as String;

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

      final phone = (json['phone'] ?? '') as String;

      return User(id: userId, phone: phone, platforms: platformsList);
    } catch (e) {
      throw Exception('Failed to parse User: $e. JSON: $json');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'platforms': platforms.map((p) => p.toJson()).toList(),
    };
  }
}
