import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:aavak_egs/services/razorpay_service.dart';
import 'package:aavak_egs/services/storage_service.dart';
import 'package:aavak_egs/services/app_icon_service.dart';
import 'package:aavak_egs/services/api/order_api_service.dart';
import 'package:aavak_egs/services/api/cart_api_service.dart';
import 'package:aavak_egs/services/cart_service.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/modules/home/home_controller.dart';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/models/order_model.dart';
import 'package:aavak_egs/utils/loading_dialog.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'dart:developer';
import 'dart:typed_data';
import 'package:aavak_egs/utils/snackbar_utils.dart';

enum PaymentMethodType {
  aavakCoins,
  upi,
  wallet,
  netbanking,
  card,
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
  final totalAmount = 0.0.obs;
  final orderDetails = Rx<Map<String, dynamic>?>(null);

  // Checkout session (created after selecting payment method)
  CheckoutSessionModel? checkoutSession;
  RazorpayOrderModel? razorpayOrder;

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

  // Get user contact (phone number) - required for Razorpay
  Future<String> _getUserContact() async {
    try {
      final homeController = Get.find<HomeController>();
      // Try to get from profile first
      if (homeController.profile.value?.phone != null &&
          homeController.profile.value!.phone.isNotEmpty) {
        return homeController.profile.value!.phone;
      }
      // Fallback to phoneNumber from HomeController
      if (homeController.phoneNumber.value.isNotEmpty) {
        return homeController.phoneNumber.value;
      }
      // Last resort: try AuthService directly
      final phone = await AuthService.getPhoneNumber();
      return phone ?? '';
    } catch (e) {
      // Final fallback
      final phone = await AuthService.getPhoneNumber();
      return phone ?? '';
    }
  }

  String get _userEmail {
    // Email is optional for Razorpay, use default
    return 'customer@example.com';
  }

  @override
  void onInit() {
    super.onInit();
    _razorpayService.initialize();

    // Get payment details from arguments
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      // Check if checkout session is already provided (buy-now flow)
      if (args['checkoutSession'] != null) {
        checkoutSession = args['checkoutSession'] as CheckoutSessionModel;
        totalAmount.value = checkoutSession!.amountToPay;
        log('✅ Using existing checkout session: ${checkoutSession!.id}');
      } else {
        final amount = args['totalAmount'];
        totalAmount.value = amount is int
            ? amount.toDouble()
            : (amount as double? ?? 0.0);
      }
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
      log(
        'Enabled card networks: ${cards.keys.where((k) => cards[k] == true).toList()}',
      );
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

      // Get address ID from order details
      final addressId = orderDetails.value?['addressId'] as String?;
      if (addressId == null || addressId.isEmpty) {
        SnackBarUtils.showSimple(
          title: 'Address Required',
          message: 'Please select a delivery address',
          color: Colors.orange,
        );
        isProcessingPayment.value = false;
        return;
      }

      // Determine payment method string for API
      String paymentMethodString;
      bool isPrepaid = false;

      switch (method.type) {
        case PaymentMethodType.aavakCoins:
          // Treat Aavak Coins as COD for now (or could be PREPAID with coins)
          paymentMethodString = 'COD';
          break;
        case PaymentMethodType.payOnDelivery:
          paymentMethodString = 'COD';
          break;
        case PaymentMethodType.upi:
        case PaymentMethodType.wallet:
        case PaymentMethodType.netbanking:
        case PaymentMethodType.card:
          paymentMethodString = 'PREPAID';
          isPrepaid = true;
          break;
      }

      // Step 1: Create checkout session (if not already provided from buy-now)
      if (checkoutSession == null) {
        LoadingDialog.show(message: 'Creating checkout session...');
        final checkoutResponse = await OrderApiService.instance
            .checkoutFromCart(
              addressId: addressId,
              paymentMethod: paymentMethodString,
              // TODO: Add couponCode and coinsToApply if needed
            );
        LoadingDialog.hide();

        if (checkoutResponse.status != ApiStatus.success) {
          isProcessingPayment.value = false;
          SnackBarUtils.showSimple(
            title: 'Checkout Failed',
            message: checkoutResponse.message.isNotEmpty
                ? checkoutResponse.message
                : 'Failed to create checkout session',
            color: Colors.red,
          );
          return;
        }

        checkoutSession = checkoutResponse.data;
        log('✅ Checkout session created: ${checkoutSession!.id}');
      } else {
        log('✅ Using existing checkout session: ${checkoutSession!.id}');
      }

      // Update total amount from checkout session (includes taxes, shipping, etc.)
      totalAmount.value = checkoutSession!.amountToPay;
      log('   Amount to pay: ₹${checkoutSession!.amountToPay}');

      // Step 2: Process payment based on method type
      if (isPrepaid) {
        // For PREPAID methods, initiate Razorpay payment
        await _processPrepaidPayment(method);
      } else {
        // For COD/Aavak Coins, order is confirmed immediately
        _handleDirectPaymentSuccess(method.name);
      }
    } catch (e) {
      isProcessingPayment.value = false;
      LoadingDialog.hide();
      SnackBarUtils.showSimple(
        title: 'Payment Failed',
        message: 'Failed to process payment: $e',
        color: Colors.red,
      );
    }
  }

  /// Common function to handle post-payment success flow
  /// Clears cart and navigates back to dashboard
  Future<void> _handlePaymentSuccessFlow({
    required Map<String, dynamic>? result,
  }) async {
    // Clear cart after successful payment
    LoadingDialog.show(message: 'Clearing cart...');
    try {
      // Clear cart on server
      final clearResponse = await CartApiService.instance.clearCart();
      if (clearResponse.status == ApiStatus.success) {
        log('✅ Cart cleared on server after payment');
      } else {
        log('⚠️ Failed to clear cart on server: ${clearResponse.message}');
      }
    } catch (e) {
      log('⚠️ Failed to clear cart after payment: $e');
      // Continue anyway - cart clearing is not critical
    }

    // Clear local cart to update UI immediately
    try {
      CartService.instance.clear();
      log('✅ Local cart cleared');
    } catch (e) {
      log('⚠️ Failed to clear local cart: $e');
    }

    LoadingDialog.hide();

    // Close payment screen if result is provided
    if (result != null) {
      Get.back(result: result);
    }

    SnackBarUtils.showSimple(
      title: 'Payment Successful',
      message: 'Your order has been placed successfully!',
      color: Colors.green,
    );

    // Pop navigation stack until dashboard is reached
    Get.until((route) => route.settings.name == RouterUtils.dashboard);
  }

  /// Handle success for direct payments (Aavak Coins, COD)
  Future<void> _handleDirectPaymentSuccess(String methodName) async {
    isProcessingPayment.value = false;

    await _handlePaymentSuccessFlow(
      result: {'success': true, 'method': methodName},
    );
  }

  /// Process prepaid payment methods (UPI, Card, Wallet, Netbanking)
  Future<void> _processPrepaidPayment(PaymentMethod method) async {
    if (checkoutSession == null) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Checkout session not found',
        color: Colors.red,
      );
      return;
    }

    // Get phone number for Razorpay (required field)
    final contact = await _getUserContact();
    if (contact.isEmpty) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Phone Number Required',
        message: 'Please ensure your phone number is set in your profile',
        color: Colors.orange,
      );
      return;
    }

    // Step 1: Initiate Razorpay payment
    LoadingDialog.show(message: 'Initializing payment...');
    final paymentResponse = await OrderApiService.instance.initiatePayment(
      sessionId: checkoutSession!.id,
    );
    LoadingDialog.hide();

    if (paymentResponse.status != ApiStatus.success) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Payment Failed',
        message: paymentResponse.message.isNotEmpty
            ? paymentResponse.message
            : 'Failed to initialize payment',
        color: Colors.red,
      );
      return;
    }

    razorpayOrder = paymentResponse.data;
    log('💳 Razorpay payment initialized:');
    log('   Order ID: ${razorpayOrder!.orderId}');
    log('   Razorpay Order ID: ${razorpayOrder!.razorpayOrderId}');
    log('   Amount: ₹${razorpayOrder!.amount}');

    // Step 2: Process based on payment method type
    switch (method.type) {
      case PaymentMethodType.upi:
        if (selectedPaymentMethod.value?.id.contains('@') == true) {
          await _processUpiIdPaymentWithRazorpay(
            selectedPaymentMethod.value!.id,
          );
        } else {
          await _processUpiPaymentWithRazorpay();
        }
        break;

      case PaymentMethodType.wallet:
        await _processWalletPaymentWithRazorpay();
        break;

      case PaymentMethodType.netbanking:
        await _processNetbankingPaymentWithRazorpay();
        break;

      case PaymentMethodType.card:
        await _processCardPaymentWithRazorpay();
        break;

      default:
        isProcessingPayment.value = false;
        SnackBarUtils.showSimple(
          title: 'Error',
          message: 'Unsupported payment method',
          color: Colors.red,
        );
    }
  }

  // Process UPI payment via Razorpay with specific app (using Razorpay order)
  Future<void> _processUpiPaymentWithRazorpay() async {
    final contact = await _getUserContact();
    if (contact.isEmpty) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Phone Number Required',
        message: 'Please ensure your phone number is set in your profile',
        color: Colors.orange,
      );
      return;
    }
    if (razorpayOrder == null) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Razorpay order not initialized',
        color: Colors.red,
      );
      return;
    }

    final selectedApp = selectedUpiApp.value;

    if (selectedApp == null) {
      // Fallback: if discovery returned no apps, open system chooser via Razorpay
      if (upiApps.isEmpty) {
        log(
          '🔵 No UPI app selected and none discovered. Opening system UPI chooser.',
        );

        final amountInPaise = ((razorpayOrder!.amount * 100).round()).toInt();

        await _razorpayService.submitUpiPayment(
          amount: amountInPaise,
          contact: contact,
          upiPackageName: '', // Empty -> system chooser
          email: _userEmail,
          orderId: razorpayOrder!.razorpayOrderId,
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
      isProcessingPayment.value = false;
      return;
    }

    log('🔵 Processing UPI payment via ${selectedApp.name}');
    log('🔵 Amount: ₹${razorpayOrder!.amount}');
    log('🔵 Package: ${selectedApp.id}');

    final amountInPaise = (razorpayOrder!.amount * 100).toInt();

    // Submit UPI payment to specific app using Razorpay order
    await _razorpayService.submitUpiPayment(
      amount: amountInPaise,
      contact: contact,
      upiPackageName: selectedApp.id,
      email: _userEmail.isNotEmpty ? _userEmail : 'customer@example.com',
      orderId: razorpayOrder!.razorpayOrderId,
      onSuccess: _handleRazorpaySuccess,
      onError: _handleRazorpayError,
    );

    log('🔵 UPI payment submitted to ${selectedApp.name}');
  }

  /// Process UPI payment with specific UPI ID (VPA) using Razorpay order
  Future<void> _processUpiIdPaymentWithRazorpay(String vpa) async {
    if (razorpayOrder == null) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Razorpay order not initialized',
        color: Colors.red,
      );
      return;
    }

    if (vpa.isEmpty) {
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Please enter UPI ID',
        color: Colors.red,
      );
      isProcessingPayment.value = false;
      return;
    }

    // Validate UPI ID
    if (!_storageService.isValidUpiId(vpa)) {
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Invalid UPI ID format',
        color: Colors.red,
      );
      isProcessingPayment.value = false;
      return;
    }

    log('🔵 Processing UPI payment with VPA: $vpa');

    final amountInPaise = (razorpayOrder!.amount * 100).toInt();

    // Get contact for Razorpay
    final contact = await _getUserContact();
    if (contact.isEmpty) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Phone Number Required',
        message: 'Please ensure your phone number is set in your profile',
        color: Colors.orange,
      );
      return;
    }

    // Save UPI ID for future use
    await _storageService.saveUpiId(vpa);
    await _loadRecentUpiIds();

    // Submit payment with VPA using Razorpay order
    await _razorpayService.submitUpiPayment(
      amount: amountInPaise,
      contact: contact,
      upiPackageName: '', // Empty for VPA payments
      vpa: vpa,
      email: _userEmail.isNotEmpty ? _userEmail : 'customer@example.com',
      orderId: razorpayOrder!.razorpayOrderId,
      onSuccess: _handleRazorpaySuccess,
      onError: _handleRazorpayError,
    );

    log('🔵 UPI payment submitted with VPA: $vpa');
  }

  /// Process UPI payment with specific UPI ID (VPA) - Public method for backward compatibility
  Future<void> processUpiIdPayment(String vpa) async {
    // This method is called from UI, but we need checkout session first
    // So we'll create it here if not exists
    if (checkoutSession == null) {
      // This shouldn't happen as handleContinuePayment should be called first
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Please select payment method first',
        color: Colors.red,
      );
      return;
    }
    await _processUpiIdPaymentWithRazorpay(vpa);
  }

  // Process wallet payment via Razorpay (using Razorpay order)
  Future<void> _processWalletPaymentWithRazorpay() async {
    if (razorpayOrder == null) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Razorpay order not initialized',
        color: Colors.red,
      );
      return;
    }
    log('Processing wallet payment');

    final amountInPaise = (razorpayOrder!.amount * 100).toInt();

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

    // Get contact for Razorpay
    final contact = await _getUserContact();
    if (contact.isEmpty) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Phone Number Required',
        message: 'Please ensure your phone number is set in your profile',
        color: Colors.orange,
      );
      return;
    }

    await _razorpayService.submitWalletPayment(
      amount: amountInPaise,
      contact: contact,
      email: _userEmail,
      orderId: razorpayOrder!.razorpayOrderId,
      walletName: selectedWallet,
      onSuccess: _handleRazorpaySuccess,
      onError: _handleRazorpayError,
    );
  }

  // Process card payment via Razorpay (using Razorpay's UI and order)
  Future<void> _processCardPaymentWithRazorpay() async {
    if (razorpayOrder == null) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Razorpay order not initialized',
        color: Colors.red,
      );
      return;
    }

    // Get contact for Razorpay
    final contact = await _getUserContact();
    if (contact.isEmpty) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Phone Number Required',
        message: 'Please ensure your phone number is set in your profile',
        color: Colors.orange,
      );
      return;
    }

    log('🔵 Processing card payment via Razorpay UI');

    final amountInPaise = (razorpayOrder!.amount * 100).toInt();

    // Use Razorpay's generic payment method which will show their card UI
    await _razorpayService.submitPayment(
      amount: amountInPaise,
      contact: contact,
      email: _userEmail,
      orderId: razorpayOrder!.razorpayOrderId,
      onSuccess: _handleRazorpaySuccess,
      onError: _handleRazorpayError,
    );
  }

  // Process netbanking payment via Razorpay (using Razorpay order)
  Future<void> _processNetbankingPaymentWithRazorpay() async {
    if (razorpayOrder == null) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Razorpay order not initialized',
        color: Colors.red,
      );
      return;
    }
    log('Processing netbanking payment');

    final amountInPaise = (razorpayOrder!.amount * 100).toInt();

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

    // Get contact for Razorpay
    final contact = await _getUserContact();
    if (contact.isEmpty) {
      isProcessingPayment.value = false;
      SnackBarUtils.showSimple(
        title: 'Phone Number Required',
        message: 'Please ensure your phone number is set in your profile',
        color: Colors.orange,
      );
      return;
    }

    await _razorpayService.submitNetbankingPayment(
      amount: amountInPaise,
      contact: contact,
      email: _userEmail,
      orderId: razorpayOrder!.razorpayOrderId,
      bankCode: selectedBankCode,
      onSuccess: _handleRazorpaySuccess,
      onError: _handleRazorpayError,
    );
  }

  // Process Cash on Delivery - Checkout session already created in handleContinuePayment
  // No additional processing needed, order is confirmed

  // Handle Razorpay payment success - Custom UI returns Map
  void _handleRazorpaySuccess(Map<String, dynamic> response) {
    log('Razorpay Payment Success');
    log('Payment ID: ${response['razorpay_payment_id']}');
    log('Order ID: ${response['razorpay_order_id']}');
    log('Signature: ${response['razorpay_signature']}');

    isProcessingPayment.value = false;

    // Verify payment on backend using API
    Future<void>(() async {
      if (razorpayOrder == null) {
        SnackBarUtils.showSimple(
          title: 'Error',
          message: 'Order information not found',
          color: Colors.red,
        );
        return;
      }

      LoadingDialog.show(message: 'Verifying payment...');

      try {
        // Verify payment using backend API
        final verifyResponse = await OrderApiService.instance.verifyPayment(
          orderId: razorpayOrder!.orderId,
          razorpayPaymentId: response['razorpay_payment_id'] ?? '',
          razorpaySignature: response['razorpay_signature'] ?? '',
        );

        LoadingDialog.hide();

        if (verifyResponse.status != ApiStatus.success) {
          SnackBarUtils.showSimple(
            title: 'Verification Failed',
            message: verifyResponse.message.isNotEmpty
                ? verifyResponse.message
                : 'Payment verification failed. Please contact support.',
            color: Colors.red,
          );
          return;
        }

        // Payment verified successfully - handle success flow
        await _handlePaymentSuccessFlow(
          result: {
            'success': true,
            'method': selectedPaymentMethod.value?.name ?? 'Razorpay',
            'paymentId': response['razorpay_payment_id'],
            'orderId': razorpayOrder!.orderId,
            'sessionId': checkoutSession?.id,
          },
        );
      } catch (e) {
        LoadingDialog.hide();
        SnackBarUtils.showSimple(
          title: 'Verification Error',
          message: 'Failed to verify payment: $e',
          color: Colors.red,
        );
      }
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
