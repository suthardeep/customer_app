import 'platform.dart';

class User {
  final String id;
  final String phone;
  final List<Platform> platforms;

  User({
    required this.id,
    required this.phone,
    required this.platforms,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      phone: json['phone'] as String,
      platforms: (json['platforms'] as List<dynamic>?)
              ?.map((e) => Platform.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'platforms': platforms.map((p) => p.toJson()).toList(),
    };
  }
}

