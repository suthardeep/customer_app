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
    try {
      final deviceId = (json['deviceId'] ?? '') as String;
      final fcmToken = (json['fcmToken'] ?? '') as String;
      final lastSeen = (json['lastSeen'] ?? '') as String;
      final hashToken = (json['hashToken'] ?? '') as String;

      return Device(
        deviceId: deviceId,
        fcmToken: fcmToken,
        lastSeen: lastSeen,
        hashToken: hashToken,
      );
    } catch (e) {
      throw Exception('Failed to parse Device: $e. JSON: $json');
    }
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
