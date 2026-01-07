import 'dart:io';
import 'package:aavak_egs/api/api.dart';
import 'package:aavak_egs/api/enums.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:aavak_egs/api/api_res.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/api/api_const.dart';
import 'package:aavak_egs/utils/logs_utils.dart';

class AavakEgsApiService {
  // Use the base URL from ApiConst or override it
  static String get baseUrl => ApiConst.baseUrl;

  // Platform identifier for app1 (aavak-retail)
  static const String platform = 'aavak-retail';

  // Enable/disable API logging
  static const bool enableLogging = true;

  // Get device ID
  static Future<String> getDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      var androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    } else if (Platform.isIOS) {
      var iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor ?? '';
    }
    return '';
  }

  // Helper method to format phone number to E.164 format
  static String _formatPhoneNumber(String phone) {
    String cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');

    if (!cleaned.startsWith('+')) {
      if (cleaned.startsWith('0')) {
        cleaned = cleaned.substring(1);
      }
      if (!cleaned.startsWith('91')) {
        cleaned = '+91$cleaned';
      } else {
        cleaned = '+$cleaned';
      }
    }

    return cleaned;
  }

  // Get FCM token - This should be implemented with Firebase Cloud Messaging
  static Future<String> getFcmToken() async {
    return '';
  }

  // Send OTP
  static Future<ApiRes<dynamic>> sendOtp(String phone, [bool isSignup = false]) async {
    try {
      final formattedPhone = _formatPhoneNumber(phone);

      final endPoint = ApiConst.sendOtp;
      final bodyMap = {
        'phone': formattedPhone,
        "isNewUser": isSignup,
        "userType": "customer",
      };

      final apiRes = await Api.client.post<dynamic>(
        requestBody: bodyMap,
        endPoint: endPoint,
      );

      return apiRes;
    } catch (e) {
      return ApiRes.copy(status: ApiStatus.error, message: 'Error: $e');
    }
  }

  // Verify OTP
  static Future<ApiRes<dynamic>> verifyOtp({
    required String phone,
    required String otp,
    String? name,
  }) async {
    try {
      final formattedPhone = _formatPhoneNumber(phone);
      final deviceId = await getDeviceId();
      final fcmToken = await getFcmToken();

      final endPoint = ApiConst.verifyOtp;
      final bodyMap = {
        'phone': formattedPhone,
        'otp': otp,
        'fullName': name,
        'deviceId': deviceId,
        'fcmToken': fcmToken,
        'platform': platform,
      };

      final apiRes = await Api.client.post<dynamic>(
        requestBody: bodyMap,
        endPoint: endPoint,
      );

      return apiRes;
    } catch (e, stackTrace) {
      LogsUtils.error(
        'Error in verifyOtp: $e',
        error: e,
        stackTrace: stackTrace,
        name: 'App1ApiService',
      );
      return ApiRes.copy(status: ApiStatus.error, message: 'Error: $e');
    }
  }

  // Refresh token
  static Future<ApiRes<dynamic>> refreshToken(String refreshToken) async {
    try {
      final deviceId = await getDeviceId();
      final fcmToken = await getFcmToken();

      final endPoint = ApiConst.refreshToken;
      final bodyMap = {
        'refreshToken': refreshToken,
        'deviceId': deviceId,
        'fcmToken': fcmToken,
      };

      final apiRes = await Api.client.post<dynamic>(
        requestBody: bodyMap,
        endPoint: endPoint,
      );

      if (apiRes.status == ApiStatus.success) {
        try {
          if (apiRes.data is Map<String, dynamic>) {
            final data = apiRes.data as Map<String, dynamic>;
            final access = (data['accessToken'] ?? data['access_token']) as String?;
            final refresh = (data['refreshToken'] ?? data['refresh_token']) as String?;
            if (access != null && refresh != null) {
              final existingHashToken = await AuthService.getHashToken();
              await AuthService.saveTokens(
                accessToken: access,
                refreshToken: refresh,
                hashToken: existingHashToken ?? '',
              );
            }
          }
        } catch (e) {
          LogsUtils.error(
            'Error saving tokens after refresh: $e',
            name: 'App1ApiService',
          );
        }

        return apiRes;
      }

      return apiRes;
    } catch (e) {
      return ApiRes.copy(status: ApiStatus.error, message: 'Error: $e');
    }
  }

  // Helper method to refresh token automatically on auth failure
  static Future<bool> refreshTokenIfNeeded() async {
    // Delegate to centralized Api refresh helper
    try {
      return await Api.client.refreshAuthToken();
    } catch (e) {
      LogsUtils.error('refreshTokenIfNeeded failed: $e', name: 'App1ApiService');
      return false;
    }
  }

  // Get user profile with automatic token refresh
  static Future<ApiRes<dynamic>> getProfile() async {
    try {
      final endPoint = ApiConst.getProfile;
      final apiRes = await Api.client.get<dynamic>(endPoint: endPoint);

      // If apiRes is error, attempt refresh
      if (apiRes.status == ApiStatus.error) {
        LogsUtils.info(
          '⚠️ Token expired, attempting to refresh...',
          name: 'App1ApiService',
        );
        final refreshed = await refreshTokenIfNeeded();
        if (refreshed) {
          final retryRes = await Api.client.get<dynamic>(endPoint: endPoint);
          return retryRes;
        }
      }

      return apiRes;
    } catch (e, stackTrace) {
      LogsUtils.error(
        'Error in getProfile: $e',
        error: e,
        stackTrace: stackTrace,
        name: 'App1ApiService',
      );
      return ApiRes.copy(status: ApiStatus.error, message: 'Error: $e');
    }
  }

  // Cross-app login
  static Future<ApiRes<dynamic>> crossAppLogin({
    required String sourceApp,
    required String targetApp,
    required String hashToken,
  }) async {
    try {
      final deviceId = await getDeviceId();

      final endPoint = ApiConst.crossAppLogin;
      final bodyMap = {
        'sourceApp': sourceApp,
        'targetApp': targetApp,
        'hashToken': hashToken,
        'deviceId': deviceId,
      };

      final apiRes = await Api.client.post<dynamic>(
        requestBody: bodyMap,
        endPoint: endPoint,
      );
      return apiRes;
    } catch (e) {
      return ApiRes.copy(status: ApiStatus.error, message: 'Error: $e');
    }
  }

  // Update profile
  static Future<ApiRes<dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      final endPoint = ApiConst.updateProfile;

      final apiRes = await Api.client.patch<dynamic>(
        requestBody: data,
        endPoint: endPoint,
      );
      return apiRes;
    } catch (e) {
      return ApiRes.copy(status: ApiStatus.error, message: 'Error: $e');
    }
  }
}
