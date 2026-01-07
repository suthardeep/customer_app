import 'dart:developer';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:get/get.dart';

/// Service class to handle Razorpay payment integration
class RazorpayService {
  static final RazorpayService _instance = RazorpayService._internal();
  factory RazorpayService() => _instance;
  RazorpayService._internal();

  late Razorpay _razorpay;
  bool _isInitialized = false;

  // Callbacks
  Function(PaymentSuccessResponse)? _onPaymentSuccess;
  Function(PaymentFailureResponse)? _onPaymentError;
  Function()? _onExternalWallet;

  /// Initialize Razorpay
  void initialize() {
    if (_isInitialized) return;

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    _isInitialized = true;

    log('Razorpay initialized successfully');
  }

  /// Open Razorpay checkout
  ///
  /// Parameters:
  /// - [amount]: Amount in paise (smallest currency unit). For ₹100, pass 10000
  /// - [orderId]: Optional order ID from your backend
  /// - [name]: Customer name
  /// - [email]: Customer email
  /// - [contact]: Customer phone number
  /// - [description]: Payment description
  /// - [onSuccess]: Success callback
  /// - [onError]: Error callback
  /// - [onExternalWallet]: External wallet callback
  Future<void> openCheckout({
    required int amount, // Amount in paise
    String? orderId,
    required String name,
    required String email,
    required String contact,
    String description = 'Payment',
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onError,
    Function()? onExternalWallet,
  }) async {
    if (!_isInitialized) {
      initialize();
    }

    // Store callbacks
    _onPaymentSuccess = onSuccess;
    _onPaymentError = onError;
    _onExternalWallet = onExternalWallet;

    var options = {
      'key': _getRazorpayKey(),
      'amount': amount, // Amount in paise
      'name': 'Aavak EGS',
      'description': description,
      'timeout': 300, // 5 minutes in seconds
      'prefill': {
        'contact': contact,
        'email': email,
        'name': name,
      },
      'theme': {
        'color': '#004660', // Your brand color
      },
    };

    // Add order ID if provided (recommended for production)
    if (orderId != null && orderId.isNotEmpty) {
      options['order_id'] = orderId;
    }

    try {
      _razorpay.open(options);
    } catch (e) {
      log('Error opening Razorpay: $e');
      Get.snackbar(
        'Error',
        'Failed to open payment gateway: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Handle successful payment
  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    log('Payment Success: ${response.paymentId}');
    log('Order ID: ${response.orderId}');
    log('Signature: ${response.signature}');

    _onPaymentSuccess?.call(response);
    _clearCallbacks();
  }

  /// Handle payment error
  void _handlePaymentError(PaymentFailureResponse response) {
    log('Payment Error: ${response.code} - ${response.message}');

    _onPaymentError?.call(response);
    _clearCallbacks();
  }

  /// Handle external wallet selection
  void _handleExternalWallet(ExternalWalletResponse response) {
    log('External Wallet: ${response.walletName}');

    _onExternalWallet?.call();
    _clearCallbacks();
  }

  /// Clear stored callbacks
  void _clearCallbacks() {
    _onPaymentSuccess = null;
    _onPaymentError = null;
    _onExternalWallet = null;
  }

  /// Get Razorpay API key based on environment
  String _getRazorpayKey() {
    // TODO: Replace with your actual Razorpay keys
    // For testing, use test key. For production, use live key.
    const bool isProduction = false;

    if (isProduction) {
      // Production key - Store securely
      return 'rzp_live_YOUR_LIVE_KEY';
    } else {
      // Test key for development
      return 'rzp_test_6R3cttORKZSBLo';
    }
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
