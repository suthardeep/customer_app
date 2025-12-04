import '../models/api_response.dart';

/// Service to handle data processing between apps
/// Modify this file to change how data is processed
class DataProcessingService {
  // Set to false to use real API calls
  static const bool testMode = true;

  /// Process data received from App 2
  /// Returns a token/response that will be sent back to App 2
  static Future<String> processDataFromApp2(String data) async {
    if (testMode) {
      // Test mode: Simulate processing with a delay
      await Future.delayed(const Duration(seconds: 1));
      final testToken = 'test_token_${DateTime.now().millisecondsSinceEpoch}';
      return testToken;
    } else {
      // Production mode: This would need a custom API endpoint
      // For now, return test token
      await Future.delayed(const Duration(seconds: 1));
      return 'processed_${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  /// Process final API call using token from App 2
  /// This is called after receiving response from App 2
  static Future<ApiResponse<Map<String, dynamic>>> processFinalApiCall(
    String tokenFromApp2,
  ) async {
    if (testMode) {
      // Test mode: Return success response
      return ApiResponse<Map<String, dynamic>>(
        statusCode: 200,
        message: 'Final API call successful (Test Mode)',
        data: {'token': tokenFromApp2},
      );
    } else {
      // Production mode: This would need a custom API endpoint
      // For now, return test response
      return ApiResponse<Map<String, dynamic>>(
        statusCode: 200,
        message: 'Final API call successful',
        data: {'token': tokenFromApp2},
      );
    }
  }
}
