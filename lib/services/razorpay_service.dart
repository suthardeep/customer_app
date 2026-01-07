import 'dart:developer';
import 'package:razorpay_flutter_customui/razorpay_flutter_customui.dart';
import 'package:get/get.dart';

/// Service class to handle Razorpay payment integration
class RazorpayService {
  static final RazorpayService _instance = RazorpayService._internal();
  factory RazorpayService() => _instance;
  RazorpayService._internal();

  late Razorpay _razorpay;
  bool _isInitialized = false;

  // Callbacks - Custom UI returns Maps, not typed objects
  Function(Map<String, dynamic>)? _onPaymentSuccess;
  Function(Map<String, dynamic>)? _onPaymentError;

  /// Initialize Razorpay
  void initialize() {
    if (_isInitialized) return;

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _isInitialized = true;

    log('Razorpay initialized successfully');
  }

  /// Submit Razorpay UPI payment with specific app
  ///
  /// This launches a specific UPI app directly, bypassing Razorpay's UI.
  ///
  /// Parameters:
  /// - [amount]: Amount in paise
  /// - [contact]: Customer phone number
  /// - [upiPackageName]: Package name of UPI app to launch (e.g., 'com.phonepe.app')
  /// - [vpa]: Optional UPI ID (e.g., 'user@upi')
  /// - [orderId]: Optional order ID from backend
  /// - [email]: Customer email
  /// - [onSuccess]: Success callback
  /// - [onError]: Error callback
  Future<void> submitUpiPayment({
    required int amount,
    required String contact,
    required String upiPackageName, // Package name of the UPI app
    String? vpa, // UPI ID
    String? orderId,
    String? email,
    required Function(Map<String, dynamic>) onSuccess,
    required Function(Map<String, dynamic>) onError,
  }) async {
    if (!_isInitialized) {
      initialize();
    }

    // Store callbacks
    _onPaymentSuccess = onSuccess;
    _onPaymentError = onError;

    // UPI-specific payment options
    var options = {
      'key': _getRazorpayKey(),
      'amount': amount,
      'currency': 'INR',
      'contact': contact,
      'method': 'upi', // Force UPI method
      '_[flow]': 'intent', // Use intent flow
    };

    // Add package name to launch specific app
    if (upiPackageName.isNotEmpty) {
      options['_[app]'] = upiPackageName;
    }

    // Add VPA if provided
    if (vpa != null && vpa.isNotEmpty) {
      options['vpa'] = vpa;
    }

    // Add optional fields
    if (email != null && email.isNotEmpty) {
      options['email'] = email;
    }

    if (orderId != null && orderId.isNotEmpty) {
      options['order_id'] = orderId;
    }

    log('UPI Payment options: $options');

    try {
      _razorpay.submit(options);
      log('UPI payment submitted for app: $upiPackageName');
    } catch (e) {
      log('Error submitting UPI payment: $e');
      Get.snackbar(
        'Error',
        'Failed to process UPI payment: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Submit Razorpay payment (Generic - for Wallet/Netbanking/Cards)
  ///
  /// Parameters:
  /// - [amount]: Amount in paise (smallest currency unit). For ₹100, pass 10000
  /// - [orderId]: Optional order ID from your backend
  /// - [contact]: Customer phone number (required)
  /// - [email]: Customer email (optional)
  /// - [onSuccess]: Success callback (receives Map with payment details)
  /// - [onError]: Error callback (receives Map with error details)
  Future<void> submitPayment({
    required int amount, // Amount in paise
    String? orderId,
    required String contact, // Customer phone
    String? email, // Customer email
    required Function(Map<String, dynamic>) onSuccess,
    required Function(Map<String, dynamic>) onError,
  }) async {
    if (!_isInitialized) {
      initialize();
    }

    // Store callbacks
    _onPaymentSuccess = onSuccess;
    _onPaymentError = onError;

    // Payment options as per official documentation
    var options = {
      'key': _getRazorpayKey(),
      'amount': amount,
      'currency': 'INR',
      'contact': contact, // Required field
    };

    // Add optional fields
    if (email != null && email.isNotEmpty) {
      options['email'] = email;
    }

    if (orderId != null && orderId.isNotEmpty) {
      options['order_id'] = orderId;
    }

    log('Payment options: $options');

    try {
      // Submit payment using custom UI - payment happens in background
      _razorpay.submit(options);
      log('Razorpay payment submitted successfully');
    } catch (e) {
      log('Error submitting Razorpay payment: $e');
      Get.snackbar(
        'Error',
        'Failed to process payment: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Handle successful payment - Custom UI returns Map objects
  void _handlePaymentSuccess(dynamic response) {
    try {
      // Custom UI returns Map instead of typed object
      final Map<String, dynamic> data = response is Map<String, dynamic>
          ? response
          : Map<String, dynamic>.from(response as Map);

      log('Payment Success: ${data['razorpay_payment_id']}');
      log('Order ID: ${data['razorpay_order_id']}');
      log('Signature: ${data['razorpay_signature']}');

      _onPaymentSuccess?.call(data);
      _clearCallbacks();
    } catch (e) {
      log('Error handling payment success: $e');
      _clearCallbacks();
    }
  }

  /// Handle payment error - Custom UI returns Map objects
  void _handlePaymentError(dynamic response) {
    try {
      // Custom UI returns Map instead of typed object
      // Handle both Map<Object?, Object?> and Map<String, dynamic>
      Map<String, dynamic> data;

      if (response is Map<String, dynamic>) {
        data = response;
      } else if (response is Map) {
        // Convert Map<Object?, Object?> to Map<String, dynamic>
        data = Map<String, dynamic>.from(
          response.map((key, value) => MapEntry(key.toString(), value)),
        );
      } else {
        log('Unexpected response type: ${response.runtimeType}');
        data = {'error': 'Unexpected error format'};
      }

      // Log all keys to debug response format
      log('Payment Error Response Keys: ${data.keys.toList()}');
      log('Payment Error Full Response: $data');

      _onPaymentError?.call(data);
      _clearCallbacks();
    } catch (e) {
      log('Error handling payment error: $e');
      // Still call error callback with basic error
      _onPaymentError?.call({
        'code': -1,
        'description': 'Error processing payment response',
      });
      _clearCallbacks();
    }
  }

  /// Clear stored callbacks
  void _clearCallbacks() {
    _onPaymentSuccess = null;
    _onPaymentError = null;
  }

  /// Get Razorpay API key based on environment
  String _getRazorpayKey() {
    // TODO: Replace with your actual Razorpay keys
    // For testing, use test key. For production, use live key.
    // Test key for development
    return 'rzp_test_6R3cttORKZSBLo';
  }

  /// Dispose Razorpay instance
  void dispose() {
    if (_isInitialized) {
      _razorpay.clear();
      _clearCallbacks();
      _isInitialized = false;
      log('Razorpay disposed');
    }
  }

  /// Create Razorpay order on backend
  ///
  /// This is a placeholder. You should implement this to call your backend API
  /// which creates an order on Razorpay server and returns the order_id
  Future<String?> createOrder({
    required int amount,
    String currency = 'INR',
    Map<String, dynamic>? notes,
  }) async {
    try {
      // TODO: Implement backend API call to create Razorpay order
      // Example:
      // final response = await dio.post('/api/razorpay/create-order', data: {
      //   'amount': amount,
      //   'currency': currency,
      //   'notes': notes,
      // });
      // return response.data['order_id'];

      log('Create order API not implemented yet');
      return null;
    } catch (e) {
      log('Error creating order: $e');
      return null;
    }
  }

  /// Verify payment signature on backend
  ///
  /// This is critical for security - always verify payment on server side
  Future<bool> verifyPayment({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    try {
      // TODO: Implement backend API call to verify payment signature
      // Example:
      // final response = await dio.post('/api/razorpay/verify-payment', data: {
      //   'order_id': orderId,
      //   'payment_id': paymentId,
      //   'signature': signature,
      // });
      // return response.data['verified'] == true;

      log('Verify payment API not implemented yet');
      return false;
    } catch (e) {
      log('Error verifying payment: $e');
      return false;
    }
  }
}
