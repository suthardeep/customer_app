import 'package:get/get.dart';
import 'package:aavak_egs/services/razorpay_service.dart';
import 'package:aavak_egs/services/upi_discovery_service.dart';
import 'package:aavak_egs/services/storage_service.dart';
import 'dart:developer';

enum PaymentMethodType { aavakCoins, upi, wallet, netbanking, payOnDelivery }

class PaymentMethod {
  final String id;
  final String name;
  final String? icon;
  final PaymentMethodType type;
  final int? balance; // For aavak coins or wallet

  PaymentMethod({
    required this.id,
    required this.name,
    this.icon,
    required this.type,
    this.balance,
  });
}

class PaymentController extends GetxController {
  // Payment details passed from previous screen
  final totalAmount = 0.obs;
  final orderDetails = Rx<Map<String, dynamic>?>(null);

  // Selected payment method
  final selectedPaymentMethod = Rx<PaymentMethod?>(null);
  final selectedUpiApp = Rx<PaymentMethod?>(null);

  // Available payment methods
  final aavakCoinsBalance = 0.obs;
  final walletBalance = 0.obs;

  // UPI Apps
  final upiApps = <PaymentMethod>[].obs;

  // Loading state
  final isProcessingPayment = false.obs;

  // Services
  final _razorpayService = RazorpayService();
  final _upiDiscoveryService = UpiDiscoveryService();
  final _storageService = StorageService();

  // Installed UPI apps
  final RxList<UpiAppInfo> installedUpiApps = <UpiAppInfo>[].obs;
  final RxList<String> recentUpiIds = <String>[].obs;
  final RxBool isLoadingUpiApps = false.obs;

  // User details - These should come from user profile/session
  // For now using placeholder values
  String get _userContact => '9999999999'; // TODO: Get from user profile
  String get _userEmail => 'customer@example.com'; // TODO: Get from user profile

  @override
  void onInit() {
    super.onInit();
    _razorpayService.initialize();

    // Get payment details from arguments
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      totalAmount.value = args['totalAmount'] ?? 0;
      orderDetails.value = args['orderDetails'];
      aavakCoinsBalance.value = args['aavakCoinsBalance'] ?? 0;
    }

    _initializePaymentMethods();
    _loadInstalledUpiApps();
    _loadRecentUpiIds();
  }

  void _initializePaymentMethods() {
    // UPI apps will be loaded dynamically
    upiApps.value = [];

    // TODO: Fetch actual wallet balance from API
    walletBalance.value = 500;
  }

  /// Load installed UPI apps from device
  Future<void> _loadInstalledUpiApps() async {
    try {
      isLoadingUpiApps.value = true;
      final apps = await _upiDiscoveryService.getInstalledApps();

      installedUpiApps.value = apps;

      // Convert to PaymentMethod format for compatibility
      upiApps.value = apps.map((app) {
        return PaymentMethod(
          id: app.packageName,
          name: app.appName,
          icon: null, // Icon will be rendered using app.iconBuilder()
          type: PaymentMethodType.upi,
        );
      }).toList();

      log('Loaded ${apps.length} installed UPI apps');
    } catch (e) {
      log('Error loading UPI apps: $e');
    } finally {
      isLoadingUpiApps.value = false;
    }
  }

  /// Public method to refresh UPI apps (clears cache and reloads)
  Future<void> refreshUpiApps() async {
    _upiDiscoveryService.clearCache();
    await _loadInstalledUpiApps();
  }

  /// Load recent UPI IDs from storage
  Future<void> _loadRecentUpiIds() async {
    try {
      final ids = await _storageService.getRecentUpiIds();
      recentUpiIds.value = ids;
      log('Loaded ${ids.length} recent UPI IDs');
    } catch (e) {
      log('Error loading UPI IDs: $e');
    }
  }

  // Select main payment method
  void selectPaymentMethod(PaymentMethod method) {
    selectedPaymentMethod.value = method;

    // Clear UPI selection if switching away from UPI
    if (method.type != PaymentMethodType.upi) {
      selectedUpiApp.value = null;
    }
  }

  // Select UPI app
  void selectUpiApp(PaymentMethod upiApp) {
    selectedUpiApp.value = upiApp;
    selectedPaymentMethod.value = upiApp;
  }

  // Check if Aavak Coins can cover the amount
  bool get canPayWithCoins => aavakCoinsBalance.value >= totalAmount.value;

  // Validate payment selection
  bool get isPaymentMethodSelected {
    if (selectedPaymentMethod.value == null) return false;

    // If UPI is selected, make sure an app is chosen
    if (selectedPaymentMethod.value!.type == PaymentMethodType.upi) {
      return selectedUpiApp.value != null;
    }

    return true;
  }

  // Handle continue button
  Future<void> handleContinuePayment() async {
    if (!isPaymentMethodSelected) {
      Get.snackbar(
        'Payment Method Required',
        'Please select a payment method to continue',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final method = selectedPaymentMethod.value!;

    // Validate Aavak Coins payment
    if (method.type == PaymentMethodType.aavakCoins) {
      if (!canPayWithCoins) {
        Get.snackbar(
          'Insufficient Balance',
          'You don\'t have enough Aavak Coins. Please select another payment method.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
    }

    try {
      isProcessingPayment.value = true;

      // Process payment based on method type
      switch (method.type) {
        case PaymentMethodType.aavakCoins:
          await _processAavakCoinsPayment();
          // Success - Aavak Coins payment is immediate
          _handleDirectPaymentSuccess(method.name);
          break;

        case PaymentMethodType.upi:
          // Opens Razorpay - callbacks will handle success/failure
          await _processUpiPayment();
          break;

        case PaymentMethodType.wallet:
          // Opens Razorpay - callbacks will handle success/failure
          await _processWalletPayment();
          break;

        case PaymentMethodType.netbanking:
          // Opens Razorpay - callbacks will handle success/failure
          await _processNetbankingPayment();
          break;

        case PaymentMethodType.payOnDelivery:
          await _processCODPayment();
          // Success - COD payment is immediate
          _handleDirectPaymentSuccess('Cash on Delivery');
          break;
      }
    } catch (e) {
      isProcessingPayment.value = false;
      Get.snackbar(
        'Payment Failed',
        'Failed to process payment: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Handle success for direct payments (Aavak Coins, COD)
  void _handleDirectPaymentSuccess(String methodName) {
    isProcessingPayment.value = false;

    Get.back(result: {'success': true, 'method': methodName});

    Get.snackbar(
      'Payment Successful',
      'Your order has been placed successfully!',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Process Aavak Coins payment
  Future<void> _processAavakCoinsPayment() async {
    // TODO: Call API to deduct coins and create order
    // This should create a debit transaction in wallet
    log('Processing Aavak Coins payment for amount: ${totalAmount.value}');

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    // TODO: Implement actual API call
    // final response = await apiService.deductCoins(
    //   amount: totalAmount.value,
    //   orderId: orderDetails.value?['orderId'],
    // );
  }

  // Process UPI payment via Razorpay with specific app
  Future<void> _processUpiPayment() async {
    final selectedApp = selectedUpiApp.value;

    if (selectedApp == null) {
      // Fallback: if discovery returned no apps, open system chooser via Razorpay
      if (installedUpiApps.isEmpty) {
        log('🔵 No UPI app selected and none discovered. Opening system UPI chooser.');

        final amountInPaise = totalAmount.value * 100;

        await _razorpayService.submitUpiPayment(
          amount: amountInPaise,
          contact: _userContact,
          upiPackageName: '', // Empty -> system chooser
          email: _userEmail,
          onSuccess: _handleRazorpaySuccess,
          onError: _handleRazorpayError,
        );
        return;
      }

      Get.snackbar(
        'Error',
        'Please select a UPI app',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    log('🔵 Processing UPI payment via ${selectedApp.name}');
    log('🔵 Total Amount: ₹${totalAmount.value}');
    log('🔵 Package: ${selectedApp.id}');

    // Convert amount to paise
    final amountInPaise = totalAmount.value * 100;
    log('🔵 Amount in paise: $amountInPaise');

    // Optional: Create order on backend first (recommended for production)
    // final orderId = await _razorpayService.createOrder(
    //   amount: amountInPaise,
    //   currency: 'INR',
    //   notes: {'order_id': orderDetails.value?['orderId']},
    // );

    log('🔵 Submitting UPI payment to specific app...');

    // Submit UPI payment to specific app
    await _razorpayService.submitUpiPayment(
      amount: amountInPaise,
      contact: _userContact,
      upiPackageName: selectedApp.id, // Package name of selected UPI app
      email: _userEmail,
      // orderId: orderId, // Uncomment when backend is ready
      onSuccess: _handleRazorpaySuccess,
      onError: _handleRazorpayError,
    );

    log('🔵 UPI payment submitted to ${selectedApp.name}');
  }

  /// Process UPI payment with specific UPI ID (VPA)
  Future<void> processUpiIdPayment(String vpa) async {
    if (vpa.isEmpty) {
      Get.snackbar('Error', 'Please enter UPI ID', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    // Validate UPI ID
    if (!_storageService.isValidUpiId(vpa)) {
      Get.snackbar('Error', 'Invalid UPI ID format', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    log('🔵 Processing UPI payment with VPA: $vpa');

    final amountInPaise = totalAmount.value * 100;

    try {
      isProcessingPayment.value = true;

      // Save UPI ID for future use
      await _storageService.saveUpiId(vpa);
      await _loadRecentUpiIds(); // Refresh list

      // Submit payment with VPA
      await _razorpayService.submitUpiPayment(
        amount: amountInPaise,
        contact: _userContact,
        upiPackageName: '', // Empty means show all UPI apps
        vpa: vpa,
        email: _userEmail,
        onSuccess: _handleRazorpaySuccess,
        onError: _handleRazorpayError,
      );

      log('🔵 UPI payment submitted with VPA: $vpa');
    } catch (e) {
      isProcessingPayment.value = false;
      Get.snackbar(
        'Error',
        'Failed to process payment: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Process wallet payment via Razorpay
  Future<void> _processWalletPayment() async {
    log('Processing wallet payment');

    final amountInPaise = totalAmount.value * 100;

    await _razorpayService.submitPayment(
      amount: amountInPaise,
      contact: _userContact,
      email: _userEmail,
      onSuccess: _handleRazorpaySuccess,
      onError: _handleRazorpayError,
    );
  }

  // Process netbanking payment via Razorpay
  Future<void> _processNetbankingPayment() async {
    log('Processing netbanking payment');

    final amountInPaise = totalAmount.value * 100;

    await _razorpayService.submitPayment(
      amount: amountInPaise,
      contact: _userContact,
      email: _userEmail,
      onSuccess: _handleRazorpaySuccess,
      onError: _handleRazorpayError,
    );
  }

  // Process Cash on Delivery
  Future<void> _processCODPayment() async {
    log('Processing COD order');

    // Simulate processing
    await Future.delayed(const Duration(seconds: 1));

    // TODO: Create COD order via API
    // final response = await apiService.createCODOrder(
    //   orderDetails: orderDetails.value,
    // );
  }

  // Handle Razorpay payment success - Custom UI returns Map
  void _handleRazorpaySuccess(Map<String, dynamic> response) {
    log('Razorpay Payment Success');
    log('Payment ID: ${response['razorpay_payment_id']}');
    log('Order ID: ${response['razorpay_order_id']}');
    log('Signature: ${response['razorpay_signature']}');

    isProcessingPayment.value = false;

    // TODO: Verify payment on backend
    // final verified = await _razorpayService.verifyPayment(
    //   orderId: response['razorpay_order_id'] ?? '',
    //   paymentId: response['razorpay_payment_id'] ?? '',
    //   signature: response['razorpay_signature'] ?? '',
    // );

    // For now, assume payment is verified
    Get.back(
      result: {
        'success': true,
        'method': selectedPaymentMethod.value?.name ?? 'Razorpay',
        'paymentId': response['razorpay_payment_id'],
        'orderId': response['razorpay_order_id'],
      },
    );

    Get.snackbar(
      'Payment Successful',
      'Your payment has been processed successfully!',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Handle Razorpay payment error - Custom UI returns Map
  void _handleRazorpayError(Map<String, dynamic> response) {
    log('Razorpay Payment Error');
    log('Full error response: $response');

    isProcessingPayment.value = false;

    String errorMessage = 'Payment failed. Please try again.';

    // Custom UI error structure: {data: {code: ..., message: ...}, type: ...}
    if (response.containsKey('data') && response['data'] is Map) {
      final data = response['data'] as Map<String, dynamic>;
      final code = data['code'];
      final message = data['message'];

      log('Error code: $code');
      log('Error message: $message');

      // If message is a JSON string, try to parse it
      if (message is String && message.contains('error')) {
        try {
          // Message might be JSON string with error details
          // Example: {"error":{"code":"BAD_REQUEST_ERROR","description":"..."}}
          errorMessage = message;

          // Try to extract description if it's JSON
          if (message.contains('description')) {
            final descStart = message.indexOf('"description":"') + 15;
            final descEnd = message.indexOf('"', descStart);
            if (descStart > 15 && descEnd > descStart) {
              errorMessage = message.substring(descStart, descEnd);
            }
          }
        } catch (e) {
          log('Failed to parse error message: $e');
          errorMessage = 'Payment failed. Please try again.';
        }
      } else if (message != null) {
        errorMessage = message.toString();
      }

      // Handle specific codes
      if (code == 0 || code == 2) {
        errorMessage = 'Payment cancelled';
      } else if (code == 100) {
        // Check if it's a SERVER_ERROR
        if (message is String && message.contains('SERVER_ERROR')) {
          errorMessage =
              'Razorpay server error. This usually happens when:\n'
              '1. Order ID is not created on backend\n'
              '2. Test mode configuration issue\n'
              '3. Temporary Razorpay server issue\n\n'
              'Try again in a moment.';
        } else {
          errorMessage = 'Payment configuration error. Please contact support.';
        }
      }
    } else {
      // Fallback for different error structure
      errorMessage =
          response['description'] ??
          response['message'] ??
          'Payment cancelled or failed. Please try again.';
    }

    Get.snackbar('Payment Failed', errorMessage, snackPosition: SnackPosition.BOTTOM);
  }

  @override
  void onClose() {
    _razorpayService.dispose();
    super.onClose();
  }

  // Handle add new UPI ID
  void addNewUpiId() {
    // Note: Custom UPI ID entry would need to be submitted to Razorpay gateway
    // For now, let Razorpay handle UPI options
    Get.snackbar(
      'UPI Payment',
      'Click Continue to see all available UPI apps on your device',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
