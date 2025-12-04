class Device {
  final String deviceId;
  final String fcmToken;
  final String lastSeen;
  final String hashToken;

  Device({
    required this.deviceId,
    required this.fcmToken,
    required this.lastSeen,
    required this.hashToken,
  });

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      deviceId: json['deviceId'] as String,
      fcmToken: json['fcmToken'] as String,
      lastSeen: json['lastSeen'] as String,
      hashToken: json['hashToken'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'deviceId': deviceId,
      'fcmToken': fcmToken,
      'lastSeen': lastSeen,
      'hashToken': hashToken,
    };
  }
}

