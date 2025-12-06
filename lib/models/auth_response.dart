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
    try {
      // Handle both snake_case (from API) and camelCase
      // Use null-aware operators to safely extract values
      final accessToken = (json['access_token'] ?? json['accessToken'] ?? '') as String;
      final refreshToken =
          (json['refresh_token'] ?? json['refreshToken'] ?? '') as String;
      final hashToken = (json['hashToken'] ?? '') as String;
      final userData = json['user'] as Map<String, dynamic>? ?? <String, dynamic>{};

      return AuthResponse(
        accessToken: accessToken,
        refreshToken: refreshToken,
        hashToken: hashToken,
        user: User.fromJson(userData),
      );
    } catch (e) {
      throw Exception('Failed to parse AuthResponse: $e. JSON: $json');
    }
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
