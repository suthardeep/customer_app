class Platform {
  final String platform;
  final String role;

  Platform({required this.platform, required this.role});

  factory Platform.fromJson(Map<String, dynamic> json) {
    return Platform(platform: json['platform'] as String, role: json['role'] as String);
  }

  Map<String, dynamic> toJson() {
    return {'platform': platform, 'role': role};
  }
}

