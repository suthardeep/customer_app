class SendOtpResponse {
  final String phone;
  final bool isNewUser;
  final int expiresIn;

  SendOtpResponse({
    required this.phone,
    required this.isNewUser,
    required this.expiresIn,
  });

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    try {
      final phone = (json['phone'] ?? '') as String;
      final isNewUser = (json['isNewUser'] ?? false) as bool;
      final expiresIn = (json['expiresIn'] ?? 0) as int;

      return SendOtpResponse(phone: phone, isNewUser: isNewUser, expiresIn: expiresIn);
    } catch (e) {
      throw Exception('Failed to parse SendOtpResponse: $e. JSON: $json');
    }
  }

  Map<String, dynamic> toJson() {
    return {'phone': phone, 'isNewUser': isNewUser, 'expiresIn': expiresIn};
  }
}
