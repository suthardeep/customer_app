class Platform {
  final String platform;
  final String role;

  Platform({required this.platform, required this.role});

  factory Platform.fromJson(Map<String, dynamic> json) {
    try {
      final platform = (json['platform'] ?? '') as String;
      final role = (json['role'] ?? 'user') as String;
      return Platform(platform: platform, role: role);
    } catch (e) {
      throw Exception('Failed to parse Platform: $e. JSON: $json');
    }
  }

  Map<String, dynamic> toJson() {
    return {'platform': platform, 'role': role};
  }
}
