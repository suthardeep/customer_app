import 'package:aavak_egs/utils/app_utils.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:aavak_egs/services/razorpay_service.dart';
import 'package:aavak_egs/services/storage_service.dart';
import 'package:aavak_egs/services/app_icon_service.dart';
import 'dart:developer';
import 'dart:typed_data';
import 'package:aavak_egs/utils/snackbar_utils.dart';

enum PaymentMethodType { aavakCoins, upi, wallet, netbanking, card, payOnDelivery }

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

  // Enabled payment methods
  final enabledWallets = <String>[].obs;
  final enabledBanks = <Map<String, String>>[].obs;
  final enabledCards = <String, bool>{}.obs;
  final hasWalletEnabled = false.obs;
  final hasNetbankingEnabled = false.obs;
  final hasCardEnabled = false.obs;

  // Loading state
  final isProcessingPayment = false.obs;

  // Services
  final _razorpayService = RazorpayService();
  final _storageService = StorageService();

  // UPI state
  final RxList<String> recentUpiIds = <String>[].obs;
  final RxBool isLoadingUpiApps = false.obs;
  final RxMap<String, Uint8List> appIconCache = <String, Uint8List>{}.obs;

  // Text controllers
  final newUpiIdController = TextEditingController();

  // User details - These should come from user profile/session
  // For now using placeholder values
  String get _userContact => AppUtils.userDetails.value.mobile;
  String get _userEmail => AppUtils.userDetails.value.email.isEmpty
      ? 'example@gmail.com'
      : AppUtils.userDetails.value.email;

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
    _loadEnabledPaymentMethods();
  }

  void _initializePaymentMethods() {
    // UPI apps will be loaded dynamically
    upiApps.value = [];
    walletBalance.value = 500;
  }

  /// Load enabled wallets and netbanking from Razorpay
  Future<void> _loadEnabledPaymentMethods() async {
    try {
      final wallets = await _razorpayService.getEnabledWalletNames();
      enabledWallets.value = wallets;
      hasWalletEnabled.value = wallets.isNotEmpty;
      log('Enabled wallets: $wallets');

      final banks = await _razorpayService.getNetbankingBanks();
      enabledBanks.value = banks;
      hasNetbankingEnabled.value = banks.isNotEmpty;
      log('Enabled banks: ${banks.length}');

      final cards = await _razorpayService.getEnabledCards();
      enabledCards.value = cards;
      hasCardEnabled.value = cards.values.any((enabled) => enabled);
      log('Enabled card networks: ${cards.keys.where((k) => cards[k] == true).toList()}');
    } catch (e) {
      log('Error loading enabled payment methods: $e');
    }
  }

  /// Load installed UPI apps from Razorpay
  Future<void> _loadInstalledUpiApps() async {
    try {
      isLoadingUpiApps.value = true;
      final rzpApps = await _razorpayService.getSupportedUpiApps();

      upiApps.value = rzpApps
          .map((e) {
            final pkg = e['packageName'] ?? '';
            final name = e['appName'] ?? (pkg.isNotEmpty ? pkg : 'UPI App');
            final iconBase64 = e['icon'] ?? '';
            return PaymentMethod(
              id: pkg,
              name: name,
              icon: iconBase64,
              type: PaymentMethodType.upi,
            );
          })
          .where((m) => m.id.isNotEmpty || m.name.isNotEmpty)
          .toList();

      log(
        'Loaded ${upiApps.length} UPI apps from Razorpay: ${upiApps.map((m) => m.name).toList()}',
      );

      // Load actual app icons
      await _loadAppIcons();
    } catch (e) {
      log('Error loading UPI apps: $e');
    } finally {
      isLoadingUpiApps.value = false;
    }
  }

  /// Load actual app icons from Android
  Future<void> _loadAppIcons() async {
    for (final app in upiApps) {
      if (app.id.isNotEmpty) {
        try {
          final iconBytes = await AppIconService.getAppIcon(app.id);
          if (iconBytes != null) {
            appIconCache[app.id] = iconBytes;
            log('Loaded icon for ${app.name}');
          }
        } catch (e) {
          log('Failed to load icon for ${app.name}: $e');
        }
      }
    }
  }

  /// Public method to refresh UPI apps
  Future<void> refreshUpiApps() async {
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

    // If UPI is selected, check if it's a VPA (contains @) or a UPI app
    if (selectedPaymentMethod.value!.type == PaymentMethodType.upi) {
      // VPA (saved UPI ID) is valid if it contains @
      if (selectedPaymentMethod.value!.id.contains('@')) {
        return true;
      }
      // Otherwise check if a UPI app is selected
      return selectedUpiApp.value != null;
    }

    return true;
  }

  // Handle continue button
  Future<void> handleContinuePayment() async {
    if (!isPaymentMethodSelected) {
      SnackBarUtils.showSimple(
        title: 'Payment Method Required',
        message: 'Please select a payment method to continue',
        color: Colors.orange,
      );
      return;
    }

    final method = selectedPaymentMethod.value!;

    // Validate Aavak Coins payment
    if (method.type == PaymentMethodType.aavakCoins) {
      if (!canPayWithCoins) {
        SnackBarUtils.showSimple(
          title: 'Insufficient Balance',
          message:
              'You don\'t have enough Aavak Coins. Please select another payment method.',
          color: Colors.orange,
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
          // Check if it's a saved UPI ID (VPA) or UPI app
          if (selectedPaymentMethod.value?.id.contains('@') == true) {
            await processUpiIdPayment(selectedPaymentMethod.value!.id);
          } else {
            // Opens Razorpay - callbacks will handle success/failure
            await _processUpiPayment();
          }
          break;

        case PaymentMethodType.wallet:
          // Opens Razorpay - callbacks will handle success/failure
          await _processWalletPayment();
          break;

        case PaymentMethodType.netbanking:
          // Opens Razorpay - callbacks will handle success/failure
          await _processNetbankingPayment();
          break;

        case PaymentMethodType.card:
          // Opens Razorpay - callbacks will handle success/failure
          await _processCardPayment();
          break;

        case PaymentMethodType.payOnDelivery:
          await _processCODPayment();
          // Success - COD payment is immediate
          _handleDirectPaymentSuccess('Cash on Delivery');
          break;
      }
    } catch (e) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Payment Failed',
        message: 'Failed to process payment: $e',
        color: Colors.red,
      );
    } finally {
      // Ensure processing state is reset even if catch doesn't trigger
      if (isProcessingPayment.value) {
        isProcessingPayment.value = false;
      }
    }
  }

  /// Handle success for direct payments (Aavak Coins, COD)
  void _handleDirectPaymentSuccess(String methodName) {
    isProcessingPayment.value = false;

    Get.back(result: {'success': true, 'method': methodName});

    SnackBarUtils.showSimple(
      title: 'Payment Successful',
      message: 'Your order has been placed successfully!',
      color: Colors.green,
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
      if (upiApps.isEmpty) {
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

      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Please select a UPI app',
        color: Colors.red,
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
      email: _userEmail.isNotEmpty ? _userEmail : 'customer@example.com',
      // orderId: orderId, // Uncomment when backend is ready
      onSuccess: _handleRazorpaySuccess,
      onError: _handleRazorpayError,
    );

    log('🔵 UPI payment submitted to ${selectedApp.name}');
  }

  /// Process UPI payment with specific UPI ID (VPA)
  Future<void> processUpiIdPayment(String vpa) async {
    if (vpa.isEmpty) {
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Please enter UPI ID',
        color: Colors.red,
      );
      return;
    }

    // Validate UPI ID
    if (!_storageService.isValidUpiId(vpa)) {
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Invalid UPI ID format',
        color: Colors.red,
      );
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
        upiPackageName: '', // Empty for VPA payments
        vpa: vpa,
        email: _userEmail.isNotEmpty ? _userEmail : 'customer@example.com',
        onSuccess: _handleRazorpaySuccess,
        onError: _handleRazorpayError,
      );

      log('🔵 UPI payment submitted with VPA: $vpa');
    } catch (e) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Failed to process payment: $e',
        color: Colors.red,
      );
    }
  }

  // Process wallet payment via Razorpay
  Future<void> _processWalletPayment() async {
    log('Processing wallet payment');

    final amountInPaise = totalAmount.value * 100;

    // Fetch enabled wallets
    final wallets = await _razorpayService.getEnabledWalletNames();
    if (wallets.isEmpty) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'No Wallets Enabled',
        message:
            'Your Razorpay account does not have wallets enabled or accessible with the current key.',
        color: Colors.orange,
      );
      return;
    }

    final selectedWallet = wallets.first;
    log('Selected wallet: $selectedWallet');

    // Optional: create order on backend
    String? orderId;
    try {
      orderId = await _razorpayService.createOrder(amount: amountInPaise);
    } catch (_) {}

    await _razorpayService.submitWalletPayment(
      amount: amountInPaise,
      contact: _userContact,
      email: _userEmail,
      orderId: orderId,
      walletName: selectedWallet,
      onSuccess: _handleRazorpaySuccess,
      onError: _handleRazorpayError,
    );
  }

  // Process card payment via Razorpay (using Razorpay's UI)
  Future<void> _processCardPayment() async {
    log('🔵 Processing card payment via Razorpay UI');

    final amountInPaise = totalAmount.value * 100;

    // Create order on backend
    final orderId = await _razorpayService.createOrder(
      amount: amountInPaise,
      notes: {'type': 'card_payment'},
    );

    if (orderId == null) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Failed to create order. Please try again.',
        color: Colors.red,
      );
      return;
    }

    // Use Razorpay's generic payment method which will show their card UI
    await _razorpayService.submitPayment(
      amount: amountInPaise,
      contact: _userContact,
      email: _userEmail,
      orderId: orderId,
      onSuccess: _handleRazorpaySuccess,
      onError: _handleRazorpayError,
    );
  }

  // Process netbanking payment via Razorpay
  Future<void> _processNetbankingPayment() async {
    log('Processing netbanking payment');

    final amountInPaise = totalAmount.value * 100;

    // Fetch supported banks
    final banks = await _razorpayService.getNetbankingBanks();
    if (banks.isEmpty) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'No Banks Available',
        message:
            'Netbanking methods not available for the current key. Enable in Razorpay Dashboard.',
        color: Colors.orange,
      );
      return;
    }

    final selectedBankCode = banks.first['code'] ?? '';
    log('Selected bank code: $selectedBankCode');

    // Optional: create order on backend
    String? orderId;
    try {
      orderId = await _razorpayService.createOrder(amount: amountInPaise);
    } catch (_) {}

    await _razorpayService.submitNetbankingPayment(
      amount: amountInPaise,
      contact: _userContact,
      email: _userEmail,
      orderId: orderId,
      bankCode: selectedBankCode,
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

    // Verify payment on backend; if invalid, show error
    Future<void>(() async {
      final verified = await _razorpayService.verifyPayment(
        orderId: (response['razorpay_order_id'] ?? '').toString(),
        paymentId: (response['razorpay_payment_id'] ?? '').toString(),
        signature: (response['razorpay_signature'] ?? '').toString(),
      );

      if (!verified) {
        SnackBarUtils.showSimple(
          title: 'Verification Failed',
          message: 'Payment signature verification failed. Please contact support.',
          color: Colors.red,
        );
        return;
      }

      Get.back(
        result: {
          'success': true,
          'method': selectedPaymentMethod.value?.name ?? 'Razorpay',
          'paymentId': response['razorpay_payment_id'],
          'orderId': response['razorpay_order_id'],
        },
      );

      SnackBarUtils.showSimple(
        title: 'Payment Successful',
        message: 'Your payment has been processed successfully!',
        color: Colors.green,
      );
    });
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

    SnackBarUtils.showSimple(
      title: 'Payment Failed',
      message: errorMessage,
      color: Colors.red,
    );
  }

  // Handle add new UPI ID
  void addNewUpiId() {
    final textController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Enter UPI ID'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: textController,
              decoration: const InputDecoration(
                hintText: 'yourname@upi',
                labelText: 'UPI ID',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final vpa = textController.text.trim();
              if (vpa.isNotEmpty) {
                _handleNewUpiId(vpa);
                Get.back();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _handleNewUpiId(String vpa) {
    if (!_storageService.isValidUpiId(vpa)) {
      SnackBarUtils.showSimple(
        title: 'Invalid UPI ID',
        message: 'Please enter a valid UPI ID (e.g., yourname@upi)',
        color: Colors.red,
      );
      return;
    }

    _storageService.saveUpiId(vpa);
    _loadRecentUpiIds();
    SnackBarUtils.showSimple(
      title: 'Success',
      message: 'UPI ID saved successfully',
      color: Colors.green,
    );
  }

  // Select a saved UPI ID for payment
  void selectUpiId(String vpa) {
    // This will be used when user selects a saved UPI ID
    selectedPaymentMethod.value = PaymentMethod(
      id: vpa,
      name: vpa,
      type: PaymentMethodType.upi,
    );
  }

  // Remove a saved UPI ID
  Future<void> removeUpiId(String vpa) async {
    await _storageService.removeUpiId(vpa);
    await _loadRecentUpiIds();

    // Clear selection if the removed ID was selected
    if (selectedPaymentMethod.value?.id == vpa) {
      selectedPaymentMethod.value = null;
    }

    SnackBarUtils.showSimple(
      title: 'Removed',
      message: 'UPI ID removed successfully',
      color: Colors.green,
    );
  }

  @override
  void onClose() {
    newUpiIdController.dispose();
    _razorpayService.dispose();
    super.onClose();
  }
}
