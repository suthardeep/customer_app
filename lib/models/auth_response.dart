import 'user.dart';

class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final String hashToken;
  final User user;

  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.hashToken,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      hashToken: json['hashToken'] as String,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'hashToken': hashToken,
      'user': user.toJson(),
    };
  }
}

