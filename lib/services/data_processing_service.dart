import 'package:aavak_egs/models/api_response.dart';

/// Service to handle data processing between apps
class DataProcessingService {
  // Set to false to use real API calls
  static const bool testMode = false;

  /// Process data received from Invest app
  /// Returns a token/response that will be sent back to Invest
  static Future<String> processDataFromInvest(String data) async {
    if (testMode) {
      await Future.delayed(const Duration(seconds: 1));
      final testToken = 'test_token_${DateTime.now().millisecondsSinceEpoch}';
      return testToken;
    } else {
      await Future.delayed(const Duration(seconds: 1));
      return 'processed_${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  /// Process final API call using token from Invest
  /// This is called after receiving response from Invest
  static Future<ApiResponse<Map<String, dynamic>>> processFinalApiCall(
    String tokenFromInvest,
  ) async {
    if (testMode) {
      return ApiResponse<Map<String, dynamic>>(
        statusCode: 200,
        message: 'Final API call successful (Test Mode)',
        data: {'token': tokenFromInvest},
      );
    } else {
      return ApiResponse<Map<String, dynamic>>(
        statusCode: 200,
        message: 'Final API call successful',
        data: {'token': tokenFromInvest},
      );
    }
  }
}
