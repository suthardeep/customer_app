class RefreshTokenResponse {
  final String accessToken;
  final String refreshToken;
  final String hashToken;

  RefreshTokenResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.hashToken,
  });

  factory RefreshTokenResponse.fromJson(Map<String, dynamic> json) {
    try {
      // Handle both snake_case (from API) and camelCase
      // Use null-aware operators to safely extract values
      final accessToken = (json['access_token'] ?? json['accessToken'] ?? '') as String;
      final refreshToken =
          (json['refresh_token'] ?? json['refreshToken'] ?? '') as String;
      final hashToken = (json['hashToken'] ?? '') as String;

      return RefreshTokenResponse(
        accessToken: accessToken,
        refreshToken: refreshToken,
        hashToken: hashToken,
      );
    } catch (e) {
      throw Exception('Failed to parse RefreshTokenResponse: $e. JSON: $json');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'hashToken': hashToken,
    };
  }
}
