import 'package:aavak_egs/custom/aavak_coin.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/modules/payment/payment_controller.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/utils/extension.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PaymentSelectionScreen extends GetView<PaymentController> {
  const PaymentSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.lightText),
          onPressed: () => Get.back(),
        ),
        title: Obx(
          () => Text(
            'Total Payment : ₹${controller.totalAmount.value}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.lightText,
            ),
          ),
        ),
      ),
      body: Obx(
        () => Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Aavak Coins Section
                    _buildAavakCoinsOption(),

                    const SizedBox(height: 24),

                    // Pay by UPI Section
                    _buildSectionHeader('Pay by UPI'),
                    const SizedBox(height: 12),
                    _buildUpiOptions(),

                    const SizedBox(height: 24),

                    // Other Payment Options
                    _buildSectionHeader('Other Payment Option'),
                    const SizedBox(height: 12),
                    _buildOtherPaymentOptions(),
                  ],
                ),
              ),
            ),

            // Continue Button at bottom
            _buildContinueButton(),
            10.g,
          ],
        ),
      ),
    );
  }

  /// Section header
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.lightText,
        ),
      ),
    );
  }

  /// Aavak Coins payment option
  Widget _buildAavakCoinsOption() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderEE),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const AavakCoin(size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Obx(
                () => Text(
                  '${controller.aavakCoinsBalance.value} coins',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.lightText,
                  ),
                ),
              ),
            ),
            Obx(
              () => Radio<PaymentMethodType>(
                value: PaymentMethodType.aavakCoins,
                groupValue: controller.selectedPaymentMethod.value?.type,
                onChanged: (value) {
                  if (value != null) {
                    controller.selectPaymentMethod(
                      PaymentMethod(
                        id: 'aavak_coins',
                        name: 'Aavak Coins',
                        type: PaymentMethodType.aavakCoins,
                        balance: controller.aavakCoinsBalance.value,
                      ),
                    );
                  }
                },
                activeColor: AppColors.seeAllBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// UPI payment options
  Widget _buildUpiOptions() {
    return Column(
      children: [
        // Saved UPI IDs section
        if (controller.recentUpiIds.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Saved UPI IDs',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.grey51,
                ),
              ),
            ),
          ),
          ...controller.recentUpiIds.map(
            (upiId) => _buildSavedUpiOption(
              upiId: upiId,
              isSelected: controller.selectedPaymentMethod.value?.id == upiId,
              onTap: () => controller.selectUpiId(upiId),
              onRemove: () => controller.removeUpiId(upiId),
            ),
          ),
          const SizedBox(height: 8),
        ],

        // UPI apps section
        if (controller.upiApps.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'UPI Apps',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.grey51,
                ),
              ),
            ),
          ),
          ...controller.upiApps.map(
            (upiApp) => _buildPaymentOption(
              icon: _getUpiIcon(upiApp.icon, upiApp.id, upiApp.name),
              title: upiApp.name,
              isSelected: controller.selectedUpiApp.value?.id == upiApp.id,
              onTap: () => controller.selectUpiApp(upiApp),
            ),
          ),
        ],

        // Add new UPI ID option
        _buildPaymentOption(
          icon: Icons.add,
          title: 'Add new upi id',
          isSelected: false,
          onTap: controller.addNewUpiId,
          isAddOption: true,
        ),
      ],
    );
  }

  /// Other payment options (Wallet, Netbanking, COD)
  Widget _buildOtherPaymentOptions() {
    return Column(
      children: [
        // Wallet - only show if enabled
        if (controller.hasWalletEnabled.value)
          _buildPaymentOption(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Wallet',
            isSelected:
                controller.selectedPaymentMethod.value?.type == PaymentMethodType.wallet,
            onTap: () => controller.selectPaymentMethod(
              PaymentMethod(id: 'wallet', name: 'Wallet', type: PaymentMethodType.wallet),
            ),
          ),
        // Netbanking - only show if enabled
        if (controller.hasNetbankingEnabled.value)
          _buildPaymentOption(
            icon: Icons.account_balance_outlined,
            title: 'Netbanking',
            isSelected:
                controller.selectedPaymentMethod.value?.type ==
                PaymentMethodType.netbanking,
            onTap: () => controller.selectPaymentMethod(
              PaymentMethod(
                id: 'netbanking',
                name: 'Netbanking',
                type: PaymentMethodType.netbanking,
              ),
            ),
          ),
        // Card - only show if enabled
        if (controller.hasCardEnabled.value) _buildCardPaymentOption(),
        _buildPaymentOption(
          icon: Icons.local_shipping_outlined,
          title: 'Pay on Delivery',
          isSelected:
              controller.selectedPaymentMethod.value?.type ==
              PaymentMethodType.payOnDelivery,
          onTap: () => controller.selectPaymentMethod(
            PaymentMethod(
              id: 'cod',
              name: 'Pay on Delivery',
              type: PaymentMethodType.payOnDelivery,
            ),
          ),
        ),
      ],
    );
  }

  /// Build saved UPI ID option with remove button
  Widget _buildSavedUpiOption({
    required String upiId,
    required bool isSelected,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.borderEE, width: 1)),
        ),
        child: Row(
          children: [
            // Icon
            const Icon(Icons.account_balance_wallet, size: 24, color: AppColors.deepTeal),
            const SizedBox(width: 12),

            // UPI ID
            Expanded(
              child: Text(
                upiId,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.lightText,
                ),
              ),
            ),

            // Remove button
            IconButton(
              icon: const Icon(Icons.close, size: 20, color: AppColors.grey51),
              onPressed: onRemove,
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(),
            ),

            const SizedBox(width: 8),

            // Radio button
            Radio<String>(
              value: upiId,
              groupValue: isSelected ? upiId : null,
              onChanged: (_) => onTap(),
              activeColor: AppColors.deepTeal,
            ),
          ],
        ),
      ),
    );
  }

  /// Generic payment option widget
  Widget _buildPaymentOption({
    required dynamic icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
    bool isAddOption = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.borderEE, width: 1)),
        ),
        child: Row(
          children: [
            // Icon
            if (icon is IconData)
              Icon(
                icon,
                size: 24,
                color: isAddOption ? AppColors.seeAllBlue : AppColors.grey51,
              )
            else if (icon is Widget)
              icon
            else
              Text(icon.toString(), style: const TextStyle(fontSize: 24)),

            const SizedBox(width: 12),

            // Title
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isAddOption ? AppColors.seeAllBlue : AppColors.lightText,
                ),
              ),
            ),

            // Radio button (not shown for add option)
            if (!isAddOption)
              Radio<bool>(
                value: true,
                groupValue: isSelected ? true : false,
                onChanged: (_) => onTap(),
                activeColor: AppColors.seeAllBlue,
              ),
          ],
        ),
      ),
    );
  }

  /// Get UPI app icon widget
  Widget _getUpiIcon(String? iconBase64, String packageName, String appName) {
    // First try to get icon from cache (actual app icon)
    final cachedIcon = controller.appIconCache[packageName];
    if (cachedIcon != null) {
      return Image.memory(cachedIcon, width: 24, height: 24, fit: BoxFit.contain);
    }

    // Try to decode base64 icon if available
    if (iconBase64 != null && iconBase64.isNotEmpty) {
      try {
        final bytes = base64Decode(iconBase64);
        return Image.memory(
          bytes,
          width: 24,
          height: 24,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) =>
              _getFallbackIcon(packageName, appName),
        );
      } catch (e) {
        return _getFallbackIcon(packageName, appName);
      }
    }

    return _getFallbackIcon(packageName, appName);
  }

  /// Build card payment option (uses Razorpay's UI for card input)
  Widget _buildCardPaymentOption() {
    final isSelected =
        controller.selectedPaymentMethod.value?.type == PaymentMethodType.card;

    return InkWell(
      onTap: () => controller.selectPaymentMethod(
        PaymentMethod(
          id: 'card',
          name: 'Credit/Debit Card',
          type: PaymentMethodType.card,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.borderEE, width: 1)),
        ),
        child: Row(
          children: [
            // Icon
            const Icon(Icons.credit_card, size: 24, color: AppColors.deepTeal),
            const SizedBox(width: 12),

            // Title with hint
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Credit/Debit Card',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.lightText,
                    ),
                  ),
                  if (isSelected)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 12,
                            color: AppColors.grey51,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Card details will be entered securely',
                            style: TextStyle(fontSize: 11, color: AppColors.grey51),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // Radio button
            Radio<bool>(
              value: true,
              groupValue: isSelected ? true : false,
              onChanged: (_) => controller.selectPaymentMethod(
                PaymentMethod(
                  id: 'card',
                  name: 'Credit/Debit Card',
                  type: PaymentMethodType.card,
                ),
              ),
              activeColor: AppColors.seeAllBlue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _getFallbackIcon(String packageName, String appName) {
    // Fallback icons with brand colors and initials
    Color bgColor;
    String initials;
    Color textColor = Colors.white;
    final pkg = packageName.toLowerCase();
    final name = appName.toLowerCase();

    // Match against both package name and app name
    if (pkg.contains('google') ||
        pkg.contains('gpay') ||
        name.contains('google') ||
        name.contains('gpay') ||
        name == 'gpay') {
      bgColor = const Color(0xFF4285F4);
      initials = 'G';
    } else if (pkg.contains('paytm') || name.contains('paytm')) {
      bgColor = const Color(0xFF00BAF2);
      initials = 'P';
    } else if (pkg.contains('amazon') || name.contains('amazon')) {
      bgColor = const Color(0xFFFF9900);
      initials = 'A';
    } else if (pkg.contains('phonepe') || name.contains('phonepe')) {
      bgColor = const Color(0xFF5F259F);
      initials = 'PP';
    } else if (pkg.contains('bhim') || name.contains('bhim')) {
      bgColor = const Color(0xFF3776AB);
      initials = 'B';
    } else {
      bgColor = AppColors.grey;
      // Use first letter of app name
      initials = appName.isNotEmpty ? appName[0].toUpperCase() : 'U';
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(4)),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(color: textColor, fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  /// Continue button at bottom
  Widget _buildContinueButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(color: AppColors.lightShadow, blurRadius: 8, offset: Offset(0, -2)),
        ],
      ),
      child: Obx(
        () => CustomRaisedButton(
          onTap: controller.isProcessingPayment.value
              ? () {}
              : () => controller.handleContinuePayment(),
          text: controller.isProcessingPayment.value ? 'Processing...' : 'Continue',
          textColor: AppColors.white,
          isFilled: true,
          height: 48,
        ),
      ),
    );
  }
}
