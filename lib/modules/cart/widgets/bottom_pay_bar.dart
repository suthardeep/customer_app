import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/custom/custom_text.dart';
import 'package:aavak_egs/modules/cart/cart_controller.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class BottomPayBar extends StatelessWidget {
  final CartController controller;
  const BottomPayBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final grandRounded = controller.grandTotal.value.round();
      return SafeArea(
        top: false,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 6,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined, color: Colors.black54),
              const SizedBox(width: 8),
              const CustomText(text: 'Pay Via', color: Colors.black54),
              const SizedBox(width: 6),
              const CustomText(text: 'Opay UPI', fontWeight: FontWeight.bold),
              const Spacer(),
              SizedBox(
                width: 180,
                height: 50,
                child: CustomRaisedButton(
                  onTap: () => Get.snackbar('Pay', 'Proceeding to pay...'),
                  text: 'Pay ₹$grandRounded',
                  bgColor: AppColors.brandPrimary,
                  textColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
