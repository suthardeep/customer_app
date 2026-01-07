// Add your model imports here
// import 'package:aavak_egs/models/user_model.dart';

class ApiConst {
  ApiConst._();

  // Updated base URLs - Configure these using environment variables
  // Example: flutter run --dart-define=base_url=https://api.example.com
  static const String baseUrl = String.fromEnvironment(
    "base_url",
    defaultValue: "https://api.example.com",
  );
  static const String baseUrlMedia = String.fromEnvironment(
    "base_media_url",
    defaultValue: "https://media.example.com",
  );

  /// Add model here for decode on api response
  /// if UserModel then add like this UserModel:UserModel.fromJson
  static final Map<Type, Function> decoders = {
    dynamic: (t) => t,
    String: (t) => t,
    Map<String, dynamic>: (t) => t,
    // Add your model decoders here
    // UserModel: (json) => UserModel.fromApiResponse(json),
    // List<UserModel>: (json) => (json as List<dynamic>).map((e) => UserModel.fromJson(e)).toList(),
  };

  /// ++++++++++++++++++++++ Auth Endpoints +++++++++++++++++++++++
  static const String sendOtp = "auth/send-otp";
  static const String verifyOtp = "auth/verify-otp";
  static const String register = "auth/register";
  static const String login = "auth/login";
  static const String logout = "auth/logout";
  static const String refreshToken = "auth/refresh-token";
  static const String getProfile = "customer/profile";
  static const String updateProfile = "customer/profile";
  static const String crossAppLogin = "auth/cross-app-login";

  // Add your API endpoints here
  // static const String getUserDetails = "user/details";
  // static const String updateProfile = "user/update";
}

extension BaseApiExtension on String {
  String getMediaUrl() => "${ApiConst.baseUrlMedia}$this";
}
