import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/api_response.dart';
import '../models/send_otp_response.dart';
import '../models/auth_response.dart';
import '../models/profile_response.dart';
import '../models/refresh_token_response.dart';
import '../services/auth_service.dart';
import 'package:device_info_plus/device_info_plus.dart';

class ApiService {
  // Base URL - Update this to your actual API URL
  static const String baseUrl = 'https://8770c373c28f.ngrok-free.app/v1';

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
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('📤 API REQUEST');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('Method: $method');
    print('URL: $url');
    print('Headers: ${jsonEncode(headers)}');
    if (body != null) {
      print('Body: $body');
    }
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  // Helper method to log API responses
  static void _logResponse(int statusCode, String body, [String? error]) {
    if (!enableLogging) return;
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('📥 API RESPONSE');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('Status Code: $statusCode');
    if (error != null) {
      print('Error: $error');
    } else {
      print('Body: $body');
    }
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  // Get device ID
  static Future<String> getDeviceId() async {
    final deviceInfo = await DeviceInfoPlugin().deviceInfo;
    if (Platform.isAndroid) {
      var build = await (deviceInfo as AndroidDeviceInfo).id;
      return build; //UUID for Android
    } else if (Platform.isIOS) {
      var data = await (deviceInfo as IosDeviceInfo).identifierForVendor;
      return data ?? ''; //UUID for iOS
    }
    return '';
  }

  // Helper method to parse error message from API response
  static String _parseErrorMessage(Map<String, dynamic> jsonResponse) {
    final message = jsonResponse['message'];
    if (message is List) {
      // If message is an array, join all error messages
      return message.map((e) => e.toString()).join(', ');
    } else if (message is String) {
      return message;
    }
    return 'An error occurred';
  }

  // Helper method to format phone number to E.164 format
  // E.164 format: +[country code][number] (e.g., +919876543211)
  static String _formatPhoneNumber(String phone) {
    // Remove all non-digit characters except +
    String cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');

    // If phone doesn't start with +, add +91 (India) as default
    if (!cleaned.startsWith('+')) {
      // If it starts with 0, remove it
      if (cleaned.startsWith('0')) {
        cleaned = cleaned.substring(1);
      }
      // Add +91 for India if not already present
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
      // Format phone number to E.164 format
      final formattedPhone = _formatPhoneNumber(phone);

      final deviceId = await getDeviceId();
      final fcmToken = await getFcmToken();

      final url = '$baseUrl/auth/otp/send';
      final headers = {'accept': 'application/json', 'Content-Type': 'application/json'};
      final body = jsonEncode({
        'phone': formattedPhone,
        'platform': platform,
        'deviceId': deviceId,
        'fcmToken': fcmToken,
      });

      _logRequest('POST', url, headers, body);

      final response = await http.post(Uri.parse(url), headers: headers, body: body);

      _logResponse(response.statusCode, response.body);

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        return ApiResponse.fromJson(
          jsonResponse,
          (data) => SendOtpResponse.fromJson(data),
        );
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
      // Format phone number to E.164 format
      final formattedPhone = _formatPhoneNumber(phone);

      final deviceId = await getDeviceId();
      final fcmToken = await getFcmToken();

      final url = '$baseUrl/auth/otp/verify';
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

      if (response.statusCode == 200) {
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

  // Refresh token
  static Future<ApiResponse<RefreshTokenResponse>> refreshToken(
    String refreshToken,
  ) async {
    try {
      final deviceId = await getDeviceId();
      final fcmToken = await getFcmToken();

      final url = '$baseUrl/auth/refresh';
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

      if (response.statusCode == 200) {
        final refreshResponse = ApiResponse.fromJson(
          jsonResponse,
          (data) => RefreshTokenResponse.fromJson(data),
        );

        // Save new tokens
        if (refreshResponse.data != null) {
          await AuthService.saveTokens(
            accessToken: refreshResponse.data!.accessToken,
            refreshToken: refreshResponse.data!.refreshToken,
            hashToken: refreshResponse.data!.hashToken,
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

      // If unauthorized, try to refresh token
      if (response.statusCode == 401 || response.statusCode == 403) {
        print('⚠️ Token expired, attempting to refresh...');
        final refreshed = await refreshTokenIfNeeded();
        if (refreshed) {
          currentToken = await AuthService.getAccessToken() ?? accessToken;
          headers = {
            'accept': 'application/json',
            'Authorization': 'Bearer $currentToken',
          };

          _logRequest('GET', url, headers, null);

          response = await http.get(Uri.parse(url), headers: headers);

          _logResponse(response.statusCode, response.body);
        }
      }

      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        return ApiResponse.fromJson(
          jsonResponse,
          (data) => ProfileResponse.fromJson(data),
        );
      } else {
        return ApiResponse<ProfileResponse>(
          statusCode: response.statusCode,
          message: _parseErrorMessage(jsonResponse),
        );
      }
    } catch (e) {
      _logResponse(500, '', 'Error: $e');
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

      if (response.statusCode == 200) {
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

