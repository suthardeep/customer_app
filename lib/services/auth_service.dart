import 'package:aavak_egs/services/storage_service/storage.dart';

class AuthService {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _phoneNumberKey = 'phone_number';
  static const String _pendingLoginRequestKey = 'pending_login_request_from_invest';
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _hashTokenKey = 'hash_token';

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final value = await Storage.instance.read(key: _isLoggedInKey);
    return value == 'true';
  }

  // Save login state
  static Future<void> setLoggedIn(String phoneNumber) async {
    await Storage.instance.write(key: _isLoggedInKey, value: 'true');
    await Storage.instance.write(key: _phoneNumberKey, value: phoneNumber);
  }

  // Save tokens
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    required String hashToken,
  }) async {
    await Storage.instance.write(key: _accessTokenKey, value: accessToken);
    await Storage.instance.write(key: _refreshTokenKey, value: refreshToken);
    await Storage.instance.write(key: _hashTokenKey, value: hashToken);
  }

  // Get access token
  static Future<String?> getAccessToken() async {
    return await Storage.instance.read(key: _accessTokenKey);
  }

  // Get refresh token
  static Future<String?> getRefreshToken() async {
    return await Storage.instance.read(key: _refreshTokenKey);
  }

  // Get hash token
  static Future<String?> getHashToken() async {
    return await Storage.instance.read(key: _hashTokenKey);
  }

  // Logout
  static Future<void> logout() async {
    await Storage.instance.delete(key: _isLoggedInKey);
    await Storage.instance.delete(key: _phoneNumberKey);
    await Storage.instance.delete(key: _pendingLoginRequestKey);
    await Storage.instance.delete(key: _accessTokenKey);
    await Storage.instance.delete(key: _refreshTokenKey);
    await Storage.instance.delete(key: _hashTokenKey);
    await Storage.instance.deleteAll();
  }

  // Get logged in phone number
  static Future<String?> getPhoneNumber() async {
    return await Storage.instance.read(key: _phoneNumberKey);
  }

  // Set pending login request from Invest app
  static Future<void> setPendingLoginRequest(bool pending) async {
    await Storage.instance.write(key: _pendingLoginRequestKey, value: pending.toString());
  }

  // Check if there's a pending login request from Invest app
  static Future<bool> hasPendingLoginRequest() async {
    final value = await Storage.instance.read(key: _pendingLoginRequestKey);
    return value == 'true';
  }
}
