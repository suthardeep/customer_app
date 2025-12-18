import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:aavak_egs/models/api_response.dart';
import 'package:aavak_egs/models/send_otp_response.dart';
import 'package:aavak_egs/models/auth_response.dart';
import 'package:aavak_egs/models/profile_response.dart';
import 'package:aavak_egs/models/refresh_token_response.dart';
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

  // Helper method to log API requests
  static void _logRequest(
    String method,
    String url,
    Map<String, String> headers, [
    String? body,
  ]) {
    if (!enableLogging) return;
    LogsUtils.info(
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
      '📤 API REQUEST\n'
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
      'Method: $method\n'
      'URL: $url\n'
      'Headers: ${jsonEncode(headers)}\n'
      '${body != null ? 'Body: $body\n' : ''}'
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━',
      name: 'App1ApiService',
    );
  }

  // Helper method to log API responses
  static void _logResponse(int statusCode, String body, [String? error]) {
    if (!enableLogging) return;
    LogsUtils.info(
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
      '📥 API RESPONSE\n'
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
      'Status Code: $statusCode\n'
      '${error != null ? 'Error: $error\n' : 'Body: $body\n'}'
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━',
      name: 'App1ApiService',
    );
  }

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

  // Helper method to parse error message from API response
  static String _parseErrorMessage(Map<String, dynamic> jsonResponse) {
    final message = jsonResponse['message'];
    if (message is List) {
      return message.map((e) => e.toString()).join(', ');
    } else if (message is String) {
      return message;
    }
    return 'An error occurred';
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
    // TODO: Implement actual FCM token retrieval using firebase_messaging
    // Example: return await FirebaseMessaging.instance.getToken() ?? '';
    return '';
  }

  // Send OTP
  static Future<ApiResponse<SendOtpResponse>> sendOtp(String phone) async {
    try {
      final formattedPhone = _formatPhoneNumber(phone);

      final url = '$baseUrl/auth/send-otp';
      final headers = {'accept': 'application/json', 'Content-Type': 'application/json'};
      final body = jsonEncode({'phone': formattedPhone});

      _logRequest('POST', url, headers, body);

      final response = await http.post(Uri.parse(url), headers: headers, body: body);

      _logResponse(response.statusCode, response.body);

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;

      // Accept both 200 (OK) and 201 (Created) as success
      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          return ApiResponse.fromJson(
            jsonResponse,
            (data) => SendOtpResponse.fromJson(data),
          );
        } catch (parseError, stackTrace) {
          _logResponse(500, '', 'Parse Error: $parseError');
          LogsUtils.error(
            'Failed to parse sendOtp response: $parseError',
            error: parseError,
            stackTrace: stackTrace,
            name: 'App1ApiService',
          );
          return ApiResponse<SendOtpResponse>(
            statusCode: 500,
            message: 'Failed to parse response: $parseError',
          );
        }
      } else {
        return ApiResponse<SendOtpResponse>(
          statusCode: response.statusCode,
          message: _parseErrorMessage(jsonResponse),
        );
      }
    } catch (e) {
      _logResponse(500, '', 'Error: $e');
      return ApiResponse<SendOtpResponse>(statusCode: 500, message: 'Error: $e');
    }
  }

  // Verify OTP
  static Future<ApiResponse<AuthResponse>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    try {
      final formattedPhone = _formatPhoneNumber(phone);
      final deviceId = await getDeviceId();
      final fcmToken = await getFcmToken();

      final url = '$baseUrl/auth/verify-otp';
      final headers = {'accept': 'application/json', 'Content-Type': 'application/json'};
      final body = jsonEncode({
        'phone': formattedPhone,
        'otp': otp,
        'deviceId': deviceId,
        'fcmToken': fcmToken,
        'platform': platform,
      });

      _logRequest('POST', url, headers, body);

      final response = await http.post(Uri.parse(url), headers: headers, body: body);

      _logResponse(response.statusCode, response.body);

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;

      // Accept both 200 (OK) and 201 (Created) as success
      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          return ApiResponse.fromJson(
            jsonResponse,
            (data) => AuthResponse.fromJson(data),
          );
        } catch (parseError, stackTrace) {
          _logResponse(500, '', 'Parse Error: $parseError');
          LogsUtils.error(
            'Failed to parse verifyOtp response: $parseError',
            error: parseError,
            stackTrace: stackTrace,
            name: 'App1ApiService',
          );
          return ApiResponse<AuthResponse>(
            statusCode: 500,
            message: 'Failed to parse response: $parseError',
          );
        }
      } else {
        return ApiResponse<AuthResponse>(
          statusCode: response.statusCode,
          message: _parseErrorMessage(jsonResponse),
        );
      }
    } catch (e, stackTrace) {
      _logResponse(500, '', 'Error: $e');
      LogsUtils.error(
        'Error in verifyOtp: $e',
        error: e,
        stackTrace: stackTrace,
        name: 'App1ApiService',
      );
      return ApiResponse<AuthResponse>(statusCode: 500, message: 'Error: $e');
    }
  }

  // Refresh token
  static Future<ApiResponse<RefreshTokenResponse>> refreshToken(
    String refreshToken,
  ) async {
    try {
      final deviceId = await getDeviceId();
      final fcmToken = await getFcmToken();

      final url = '$baseUrl/auth/refresh-token';
      final headers = {'accept': 'application/json', 'Content-Type': 'application/json'};
      final body = jsonEncode({
        'refreshToken': refreshToken,
        'deviceId': deviceId,
        'fcmToken': fcmToken,
      });

      _logRequest('POST', url, headers, body);

      final response = await http.post(Uri.parse(url), headers: headers, body: body);

      _logResponse(response.statusCode, response.body);

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;

      // Accept both 200 (OK) and 201 (Created) as success
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final refreshResponse = ApiResponse.fromJson(
          jsonResponse,
          (data) => RefreshTokenResponse.fromJson(data),
        );

        if (refreshResponse.data != null) {
          // Get existing hashToken from storage (refresh token API doesn't return hashToken)
          final existingHashToken = await AuthService.getHashToken();

          await AuthService.saveTokens(
            accessToken: refreshResponse.data!.accessToken,
            refreshToken: refreshResponse.data!.refreshToken,
            hashToken:
                existingHashToken ?? '', // Keep existing hashToken or use empty string
          );
        }

        return refreshResponse;
      } else {
        return ApiResponse<RefreshTokenResponse>(
          statusCode: response.statusCode,
          message: _parseErrorMessage(jsonResponse),
        );
      }
    } catch (e) {
      _logResponse(500, '', 'Error: $e');
      return ApiResponse<RefreshTokenResponse>(statusCode: 500, message: 'Error: $e');
    }
  }

  // Helper method to refresh token automatically on auth failure
  static Future<bool> refreshTokenIfNeeded() async {
    final refreshTokenValue = await AuthService.getRefreshToken();
    if (refreshTokenValue == null) {
      return false;
    }

    final response = await refreshToken(refreshTokenValue);
    return response.isSuccess;
  }

  // Get user profile with automatic token refresh
  static Future<ApiResponse<ProfileResponse>> getProfile(String accessToken) async {
    try {
      var currentToken = accessToken;
      final url = '$baseUrl/auth/profile';
      var headers = {
        'accept': 'application/json',
        'Authorization': 'Bearer $currentToken',
      };

      _logRequest('GET', url, headers);

      var response = await http.get(Uri.parse(url), headers: headers);

      _logResponse(response.statusCode, response.body);

      if (response.statusCode == 401 ||
          response.statusCode == 403 ||
          response.statusCode == 400) {
        LogsUtils.info(
          '⚠️ Token expired, attempting to refresh...',
          name: 'App1ApiService',
        );
        final refreshed = await refreshTokenIfNeeded();
        if (refreshed) {
          currentToken = await AuthService.getAccessToken() ?? accessToken;
          headers = {
            'accept': 'application/json',
            'Authorization': 'Bearer $currentToken',
          };

          _logRequest('GET', url, headers);

          response = await http.get(Uri.parse(url), headers: headers);

          _logResponse(response.statusCode, response.body);
        }
      }

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;

      // Accept both 200 (OK) and 201 (Created) as success
      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          return ApiResponse.fromJson(
            jsonResponse,
            (data) => ProfileResponse.fromJson(data),
          );
        } catch (parseError, stackTrace) {
          _logResponse(500, '', 'Parse Error: $parseError');
          LogsUtils.error(
            'Failed to parse getProfile response: $parseError',
            error: parseError,
            stackTrace: stackTrace,
            name: 'App1ApiService',
          );
          return ApiResponse<ProfileResponse>(
            statusCode: 500,
            message: 'Failed to parse response: $parseError',
          );
        }
      } else {
        return ApiResponse<ProfileResponse>(
          statusCode: response.statusCode,
          message: _parseErrorMessage(jsonResponse),
        );
      }
    } catch (e, stackTrace) {
      _logResponse(500, '', 'Error: $e');
      LogsUtils.error(
        'Error in getProfile: $e',
        error: e,
        stackTrace: stackTrace,
        name: 'App1ApiService',
      );
      return ApiResponse<ProfileResponse>(statusCode: 500, message: 'Error: $e');
    }
  }

  // Cross-app login
  static Future<ApiResponse<AuthResponse>> crossAppLogin({
    required String sourceApp,
    required String targetApp,
    required String hashToken,
  }) async {
    try {
      final deviceId = await getDeviceId();

      final url = '$baseUrl/auth/cross-app-login';
      final headers = {'accept': 'application/json', 'Content-Type': 'application/json'};
      final body = jsonEncode({
        'sourceApp': sourceApp,
        'targetApp': targetApp,
        'hashToken': hashToken,
        'deviceId': deviceId,
      });

      _logRequest('POST', url, headers, body);

      final response = await http.post(Uri.parse(url), headers: headers, body: body);

      _logResponse(response.statusCode, response.body);

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;

      // Accept both 200 (OK) and 201 (Created) as success
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse.fromJson(jsonResponse, (data) => AuthResponse.fromJson(data));
      } else {
        return ApiResponse<AuthResponse>(
          statusCode: response.statusCode,
          message: _parseErrorMessage(jsonResponse),
        );
      }
    } catch (e) {
      _logResponse(500, '', 'Error: $e');
      return ApiResponse<AuthResponse>(statusCode: 500, message: 'Error: $e');
    }
  }
}
