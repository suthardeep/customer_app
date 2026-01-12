import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter_customui/razorpay_flutter_customui.dart';
import 'package:aavak_egs/services/payment_backend_service.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';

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

  /// Fallback: Get apps that support UPI via Razorpay plugin
  /// Normalizes output to a list of {appName, packageName}
  Future<List<Map<String, String>>> getSupportedUpiApps() async {
    if (!_isInitialized) initialize();

    try {
      final apps = await _razorpay.getAppsWhichSupportUpi();

      final List<Map<String, String>> normalized = [];

      if (apps is List) {
        for (final a in apps) {
          if (a is Map) {
            final appName = (a['appName'] ?? a['name'] ?? a['label'] ?? '')
                .toString();
            final packageName =
                (a['packageName'] ?? a['package'] ?? a['pkg'] ?? '').toString();
            final iconBase64 = a['icon']?.toString() ?? '';
            log(
              'UPI App: name=$appName, pkg=$packageName, hasIcon=${iconBase64.isNotEmpty}',
            );
            if (packageName.isNotEmpty || appName.isNotEmpty) {
              normalized.add({
                'appName': appName,
                'packageName': packageName,
                'icon': iconBase64,
              });
            }
          } else {
            // If plugin returns string identifiers
            final s = a.toString();
            normalized.add({'appName': s, 'packageName': s, 'icon': ''});
          }
        }
      } else if (apps is Map) {
        apps.forEach((key, value) {
          normalized.add({
            'packageName': key.toString(),
            'appName': value.toString(),
            'icon': '',
          });
        });
      }

      log(
        'Razorpay UPI apps normalized: ${normalized.map((e) => e['appName']).toList()}',
      );
      return normalized;
    } catch (e) {
      log('Error getting UPI apps via Razorpay: $e');
      return [];
    }
  }

  /// Fetch payment methods supported for the current key
  Future<Map<String, dynamic>> getPaymentMethods() async {
    if (!_isInitialized) initialize();
    try {
      final Map<dynamic, dynamic> methods = await _razorpay.getPaymentMethods();
      final Map<String, dynamic> data = methods.map(
        (key, value) => MapEntry(key.toString(), value),
      );
      log('Razorpay payment methods fetched: ${data.keys.toList()}');
      return data;
    } catch (e) {
      log('Error fetching payment methods: $e');
      return <String, dynamic>{};
    }
  }

  /// Enabled wallet names from payment methods
  Future<List<String>> getEnabledWalletNames() async {
    final methods = await getPaymentMethods();
    final wallets = methods['wallet'];
    final List<String> names = [];
    if (wallets is Map) {
      wallets.forEach((key, value) {
        if (value == true) {
          names.add(key.toString());
        }
      });
    }
    log('Enabled wallets: $names');
    return names;
  }

  /// Netbanking banks as list of {code, name}
  Future<List<Map<String, String>>> getNetbankingBanks() async {
    final methods = await getPaymentMethods();
    final nb = methods['netbanking'];
    final List<Map<String, String>> banks = [];
    if (nb is Map) {
      nb.forEach((code, name) {
        banks.add({'code': code.toString(), 'name': name.toString()});
      });
    }
    log('Netbanking banks: ${banks.map((b) => b['code']).toList()}');
    return banks;
  }

  /// Get enabled card networks from payment methods
  Future<Map<String, bool>> getEnabledCards() async {
    final methods = await getPaymentMethods();
    final Map<String, bool> enabledNetworks = {};

    // Check multiple possible card-related keys
    final keysToCheck = ['card', 'debit_card', 'credit_card', 'card_networks'];

    for (final key in keysToCheck) {
      final cardData = methods[key];
      if (cardData is bool && cardData == true) {
        enabledNetworks[key] = true;
        log('$key is enabled');
      } else if (cardData is Map) {
        cardData.forEach((network, value) {
          enabledNetworks[network.toString()] = value == true;
        });
      }
    }

    log('Card networks from Razorpay: ${enabledNetworks.keys.toList()}');
    return enabledNetworks;
  }

  /// Submit wallet payment specifying wallet name (e.g., 'paytm', 'mobikwik')
  Future<void> submitWalletPayment({
    required int amount,
    required String contact,
    String? email,
    String? orderId,
    required String walletName,
    required Function(Map<String, dynamic>) onSuccess,
    required Function(Map<String, dynamic>) onError,
  }) async {
    if (!_isInitialized) initialize();

    _onPaymentSuccess = onSuccess;
    _onPaymentError = onError;

    final options = {
      'key': _getRazorpayKey(),
      'amount': amount,
      'currency': 'INR',
      'contact': contact,
      'method': 'wallet',
      'wallet': walletName,
    };

    if (email != null && email.isNotEmpty) options['email'] = email;
    if (orderId != null && orderId.isNotEmpty) options['order_id'] = orderId;

    log('Wallet payment options: $options');
    try {
      _razorpay.submit(options);
      log('Razorpay wallet payment submitted');
    } catch (e) {
      log('Error submitting wallet payment: $e');
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Failed to process wallet payment: $e',
        color: Colors.red,
      );
    }
  }

  /// Submit netbanking payment with bank code (e.g., 'UTIB' for Axis)
  Future<void> submitNetbankingPayment({
    required int amount,
    required String contact,
    String? email,
    String? orderId,
    required String bankCode,
    required Function(Map<String, dynamic>) onSuccess,
    required Function(Map<String, dynamic>) onError,
  }) async {
    if (!_isInitialized) initialize();

    _onPaymentSuccess = onSuccess;
    _onPaymentError = onError;

    final options = {
      'key': _getRazorpayKey(),
      'amount': amount,
      'currency': 'INR',
      'contact': contact,
      'method': 'netbanking',
      'bank': bankCode,
    };

    if (email != null && email.isNotEmpty) options['email'] = email;
    if (orderId != null && orderId.isNotEmpty) options['order_id'] = orderId;

    log('Netbanking payment options: $options');
    try {
      _razorpay.submit(options);
      log('Razorpay netbanking payment submitted');
    } catch (e) {
      log('Error submitting netbanking payment: $e');
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Failed to process netbanking payment: $e',
        color: Colors.red,
      );
    }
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
    };

    // Determine flow based on whether VPA is provided
    if (vpa != null && vpa.isNotEmpty) {
      // VPA/UPI ID payment - use collect flow
      options['_[flow]'] = 'collect';
      options['vpa'] = vpa;
    } else if (upiPackageName.isNotEmpty) {
      // App-specific payment - use intent flow
      options['_[flow]'] = 'intent';
      options['upi_app_package_name'] = upiPackageName;
    } else {
      // Generic UPI (show all apps) - use intent flow
      options['_[flow]'] = 'intent';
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
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Failed to process UPI payment: $e',
        color: Colors.red,
      );
    }
  }

  /// Submit card payment
  Future<void> submitCardPayment({
    required int amount,
    required String contact,
    String? email,
    String? orderId,
    required String cardNumber,
    required String cardExpiry, // Format: MM/YY
    required String cardCvv,
    required String cardholderName,
    required Function(Map<String, dynamic>) onSuccess,
    required Function(Map<String, dynamic>) onError,
  }) async {
    if (!_isInitialized) initialize();

    _onPaymentSuccess = onSuccess;
    _onPaymentError = onError;

    final options = {
      'key': _getRazorpayKey(),
      'amount': amount,
      'currency': 'INR',
      'contact': contact,
      'method': 'card',
      'card[number]': cardNumber.replaceAll(' ', ''),
      'card[expiry]': cardExpiry,
      'card[cvv]': cardCvv,
      'card[name]': cardholderName,
    };

    if (email != null && email.isNotEmpty) options['email'] = email;
    if (orderId != null && orderId.isNotEmpty) options['order_id'] = orderId;

    log('Card payment options: $options');
    try {
      _razorpay.submit(options);
      log('Razorpay card payment submitted');
    } catch (e) {
      log('Error submitting card payment: $e');
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Failed to process card payment: $e',
        color: Colors.red,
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
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Failed to process payment: $e',
        color: Colors.red,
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

      // Log full response for debugging
      log('Payment Success Response Keys: ${data.keys.toList()}');
      log('Payment Success Full Response: $data');

      // Flatten nested `data` payload if present (some Razorpay UIs wrap
      // actual fields inside a top-level `data` key). This ensures fields
      // like `razorpay_payment_id` are available at top-level for mapping.
      final Map<String, dynamic> flat = Map<String, dynamic>.from(data);
      if (data.containsKey('data') && data['data'] is Map) {
        final inner = Map<String, dynamic>.from(data['data'] as Map);
        // Merge inner keys into flat, preferring inner values for collisions
        inner.forEach((k, v) => flat[k] = v);
      }

      // Normalize common key variants to our expected keys so callers
      // (e.g., PaymentController) always receive `razorpay_payment_id`,
      // `razorpay_order_id`, and `razorpay_signature`.
      final Map<String, dynamic> normalized = {};

      void mapIfPresent(List<String> variants, String target) {
        for (final k in variants) {
          if (flat.containsKey(k) && flat[k] != null) {
            normalized[target] = flat[k];
            return;
          }
        }
      }

      mapIfPresent([
        'razorpay_payment_id',
        'paymentId',
        'payment_id',
        'paymentid',
      ], 'razorpay_payment_id');

      mapIfPresent([
        'razorpay_order_id',
        'orderId',
        'order_id',
        'orderid',
      ], 'razorpay_order_id');

      mapIfPresent([
        'razorpay_signature',
        'signature',
        'sig',
      ], 'razorpay_signature');

      // Preserve other flattened fields as-is
      for (final k in flat.keys) {
        if (!normalized.containsKey(k)) normalized[k] = flat[k];
      }

      log('Normalized Payment Success Keys: ${normalized.keys.toList()}');

      _onPaymentSuccess?.call(normalized);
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
      // Use lightweight backend client per integration doc
      // Expects: { id, amount, currency, status, ... }
      final order = await PaymentBackendService.instance.createOrder(
        amountPaise: amount,
        currency: currency,
        notes: notes,
      );
      final orderId = order['id'] as String?;
      log('Created Razorpay order: $orderId');
      return orderId;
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
      final ok = await PaymentBackendService.instance.verifySignature(
        razorpayOrderId: orderId,
        razorpayPaymentId: paymentId,
        razorpaySignature: signature,
      );
      log('Signature verified: $ok');
      return ok;
    } catch (e) {
      log('Error verifying payment: $e');
      return false;
    }
  }
}
