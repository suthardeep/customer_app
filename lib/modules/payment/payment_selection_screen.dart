import 'package:aavak_egs/custom/aavak_coin.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/modules/payment/payment_controller.dart';
import 'package:aavak_egs/theme/app_colors.dart';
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
        // UPI apps list
        ...controller.upiApps.map((upiApp) => _buildPaymentOption(
              icon: _getUpiIcon(upiApp.id),
              title: upiApp.name,
              isSelected: controller.selectedUpiApp.value?.id == upiApp.id,
              onTap: () => controller.selectUpiApp(upiApp),
            )),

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
        _buildPaymentOption(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Wallet',
          isSelected: controller.selectedPaymentMethod.value?.type ==
              PaymentMethodType.wallet,
          onTap: () => controller.selectPaymentMethod(
            PaymentMethod(
              id: 'wallet',
              name: 'Wallet',
              type: PaymentMethodType.wallet,
            ),
          ),
        ),
        _buildPaymentOption(
          icon: Icons.account_balance_outlined,
          title: 'Netbanking',
          isSelected: controller.selectedPaymentMethod.value?.type ==
              PaymentMethodType.netbanking,
          onTap: () => controller.selectPaymentMethod(
            PaymentMethod(
              id: 'netbanking',
              name: 'Netbanking',
              type: PaymentMethodType.netbanking,
            ),
          ),
        ),
        _buildPaymentOption(
          icon: Icons.local_shipping_outlined,
          title: 'Pay on Delivery',
          isSelected: controller.selectedPaymentMethod.value?.type ==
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
          border: Border(
            bottom: BorderSide(color: AppColors.borderEE, width: 1),
          ),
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
              Text(
                icon.toString(),
                style: const TextStyle(fontSize: 24),
              ),

            const SizedBox(width: 12),

            // Title
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color:
                      isAddOption ? AppColors.seeAllBlue : AppColors.lightText,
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
  Widget _getUpiIcon(String upiId) {
    // In a real app, you'd use proper asset images
    // For now, using colored containers as placeholders
    Color iconColor;
    switch (upiId) {
      case 'googlepay':
        iconColor = const Color(0xFF4285F4);
        break;
      case 'paytm':
        iconColor = const Color(0xFF00BAF2);
        break;
      case 'amazonpay':
        iconColor = const Color(0xFFFF9900);
        break;
      default:
        iconColor = AppColors.grey;
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: iconColor,
        borderRadius: BorderRadius.circular(4),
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
          BoxShadow(
            color: AppColors.lightShadow,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Obx(
        () => CustomRaisedButton(
          onTap: controller.isProcessingPayment.value
              ? () {}
              : () => controller.handleContinuePayment(),
          text: controller.isProcessingPayment.value
              ? 'Processing...'
              : 'Continue',
          textColor: AppColors.white,
          bgBorderColor: AppColors.deepTeal,
          isFilled: true,
          height: 48,
        ),
      ),
    );
  }
}
