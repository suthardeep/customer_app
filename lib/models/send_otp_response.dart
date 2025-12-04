class SendOtpResponse {
  final String message;
  final int expiresIn;

  SendOtpResponse({required this.message, required this.expiresIn});

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    return SendOtpResponse(
      message: json['message'] as String,
      expiresIn: json['expiresIn'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {'message': message, 'expiresIn': expiresIn};
  }
}
