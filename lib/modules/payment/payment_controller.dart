import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:aavak_egs/services/razorpay_service.dart';
import 'dart:developer';

enum PaymentMethodType {
  aavakCoins,
  upi,
  wallet,
  netbanking,
  payOnDelivery,
}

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

  // Razorpay service
  final _razorpayService = RazorpayService();

  // User details (should come from user session/profile)
  String _getUserName() => 'Customer'; // TODO: Get from user profile
  String _getUserEmail() => 'customer@example.com'; // TODO: Get from user profile
  String _getUserContact() => '9999999999'; // TODO: Get from user profile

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
  }

  void _initializePaymentMethods() {
    // Initialize UPI apps
    upiApps.value = [
      PaymentMethod(
        id: 'googlepay',
        name: 'Google pay',
        icon: '🔵', // In real app, use proper assets
        type: PaymentMethodType.upi,
      ),
      PaymentMethod(
        id: 'paytm',
        name: 'Paytm',
        icon: '💙',
        type: PaymentMethodType.upi,
      ),
      PaymentMethod(
        id: 'amazonpay',
        name: 'Amazon Pay',
        icon: '🅰️',
        type: PaymentMethodType.upi,
      ),
    ];

    // TODO: Fetch actual wallet balance from API
    walletBalance.value = 500;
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

  // Process UPI payment via Razorpay
  Future<void> _processUpiPayment() async {
    log('🔵 Processing UPI payment via ${selectedUpiApp.value?.name}');
    log('🔵 Total Amount: ₹${totalAmount.value}');

    // Convert amount to paise (Razorpay requires smallest currency unit)
    final amountInPaise = totalAmount.value * 100;
    log('🔵 Amount in paise: $amountInPaise');

    // Optional: Create order on backend first (recommended for production)
    // final orderId = await _razorpayService.createOrder(
    //   amount: amountInPaise,
    //   currency: 'INR',
    //   notes: {'order_id': orderDetails.value?['orderId']},
    // );

    log('🔵 Opening Razorpay checkout...');

    // Open Razorpay checkout
    await _razorpayService.openCheckout(
      amount: amountInPaise,
      // orderId: orderId, // Uncomment when backend is ready
      name: _getUserName(),
      email: _getUserEmail(),
      contact: _getUserContact(),
      description: 'Order Payment - ${orderDetails.value?['itemCount'] ?? 0} items',
      onSuccess: _handleRazorpaySuccess,
      onError: _handleRazorpayError,
      onExternalWallet: _handleExternalWallet,
    );

    log('🔵 Razorpay checkout opened');
  }

  // Process wallet payment via Razorpay
  Future<void> _processWalletPayment() async {
    log('Processing wallet payment');

    final amountInPaise = totalAmount.value * 100;

    await _razorpayService.openCheckout(
      amount: amountInPaise,
      name: _getUserName(),
      email: _getUserEmail(),
      contact: _getUserContact(),
      description: 'Wallet Payment - ${orderDetails.value?['itemCount'] ?? 0} items',
      onSuccess: _handleRazorpaySuccess,
      onError: _handleRazorpayError,
    );
  }

  // Process netbanking payment via Razorpay
  Future<void> _processNetbankingPayment() async {
    log('Processing netbanking payment');

    final amountInPaise = totalAmount.value * 100;

    await _razorpayService.openCheckout(
      amount: amountInPaise,
      name: _getUserName(),
      email: _getUserEmail(),
      contact: _getUserContact(),
      description: 'Netbanking Payment - ${orderDetails.value?['itemCount'] ?? 0} items',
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

  // Handle Razorpay payment success
  void _handleRazorpaySuccess(PaymentSuccessResponse response) {
    log('Razorpay Payment Success');
    log('Payment ID: ${response.paymentId}');
    log('Order ID: ${response.orderId}');
    log('Signature: ${response.signature}');

    isProcessingPayment.value = false;

    // TODO: Verify payment on backend
    // final verified = await _razorpayService.verifyPayment(
    //   orderId: response.orderId ?? '',
    //   paymentId: response.paymentId ?? '',
    //   signature: response.signature ?? '',
    // );

    // For now, assume payment is verified
    Get.back(result: {
      'success': true,
      'method': selectedPaymentMethod.value?.name ?? 'Razorpay',
      'paymentId': response.paymentId,
      'orderId': response.orderId,
    });

    Get.snackbar(
      'Payment Successful',
      'Your payment has been processed successfully!',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Handle Razorpay payment error
  void _handleRazorpayError(PaymentFailureResponse response) {
    log('Razorpay Payment Error');
    log('Code: ${response.code}');
    log('Message: ${response.message}');

    isProcessingPayment.value = false;

    String errorMessage = 'Payment failed. Please try again.';

    // Handle specific error codes
    switch (response.code) {
      case 0: // Payment cancelled by user
        errorMessage = 'Payment cancelled';
        break;
      case 1: // Payment failed
        errorMessage = response.message ?? 'Payment failed. Please try again.';
        break;
      case 2: // Network error
        errorMessage = 'Network error. Please check your connection.';
        break;
      default:
        errorMessage = response.message ?? 'Payment failed. Please try again.';
    }

    Get.snackbar(
      'Payment Failed',
      errorMessage,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Handle external wallet
  void _handleExternalWallet() {
    log('External wallet selected');
    isProcessingPayment.value = false;
  }

  @override
  void onClose() {
    _razorpayService.dispose();
    super.onClose();
  }

  // Handle add new UPI ID
  void addNewUpiId() {
    // TODO: Show dialog to add new UPI ID
    Get.snackbar(
      'Add UPI ID',
      'Feature to add custom UPI ID will be implemented',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
