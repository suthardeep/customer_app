import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _phoneNumberKey = 'phone_number';
  static const String _pendingLoginRequestKey = 'pending_login_request_from_app2';
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _hashTokenKey = 'hash_token';

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  // Save login state
  static Future<void> setLoggedIn(String phoneNumber) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_phoneNumberKey, phoneNumber);
  }

  // Save tokens
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    required String hashToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, accessToken);
    await prefs.setString(_refreshTokenKey, refreshToken);
    await prefs.setString(_hashTokenKey, hashToken);
  }

  // Get access token
  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }

  // Get refresh token
  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }

  // Get hash token
  static Future<String?> getHashToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_hashTokenKey);
  }

  // Logout
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
    await prefs.remove(_phoneNumberKey);
    await prefs.remove(_pendingLoginRequestKey);
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_hashTokenKey);
  }

  // Get logged in phone number
  static Future<String?> getPhoneNumber() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_phoneNumberKey);
  }

  // Set pending login request from App 2
  static Future<void> setPendingLoginRequest(bool pending) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pendingLoginRequestKey, pending);
  }

  // Check if there's a pending login request from App 2
  static Future<bool> hasPendingLoginRequest() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_pendingLoginRequestKey) ?? false;
  }
}

