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
    return RefreshTokenResponse(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      hashToken: json['hashToken'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'hashToken': hashToken,
    };
  }
}
