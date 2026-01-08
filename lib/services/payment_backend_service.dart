import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

/// Lightweight backend client for Razorpay order + verification
class PaymentBackendService {
  PaymentBackendService._();
  static final instance = PaymentBackendService._();

  /// Base URL for the payment backend (Node/Express sample)
  /// Configure via `--dart-define` or fallback to localhost.
  static const String baseUrl = String.fromEnvironment(
    'payment_backend_base_url',
    defaultValue: 'http://localhost:3000',
  );

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  /// Create a Razorpay order on the backend.
  /// Returns the order as a Map, expects fields like `id`, `amount`, `currency`.
  Future<Map<String, dynamic>> createOrder({
    required int amountPaise,
    String currency = 'INR',
    String receipt = 'rcpt_001',
    Map<String, dynamic>? notes,
  }) async {
    final url = _uri('/orders');
    final body = {
      'amount': amountPaise,
      'currency': currency,
      'receipt': receipt,
      'notes': notes ?? {},
    };

    try {
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }

      log('ORDER_CREATE_FAILED: ${res.statusCode} ${res.body}');
      throw Exception('ORDER_CREATE_FAILED');
    } catch (e) {
      log('Order create failed: $e');
      rethrow;
    }
  }

  /// Verify payment signature on the backend.
  /// Returns true if the signature is valid.
  Future<bool> verifySignature({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final url = _uri('/verify');
    final body = {
      'razorpay_order_id': razorpayOrderId,
      'razorpay_payment_id': razorpayPaymentId,
      'razorpay_signature': razorpaySignature,
    };

    try {
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        return (data['valid'] == true);
      }

      log('SIGNATURE_VERIFY_FAILED: ${res.statusCode} ${res.body}');
      return false;
    } catch (e) {
      log('Signature verify failed: $e');
      return false;
    }
  }
}
