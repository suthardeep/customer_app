import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/product/product_detail_controller.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/custom/custom_button.dart';

class BottomActions extends StatelessWidget {
  const BottomActions({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailController>();
    return Container(
      padding: const EdgeInsets.all(16),
      margin: EdgeInsets.only(bottom: Get.mediaQuery.viewPadding.bottom),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(50),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: CustomRaisedButton(
              onTap: controller.addToCart,
              text: 'Add to cart',
              bgColor: Colors.white,
              textColor: AppColors.favoriteBlue,
              bgBorderColor: AppColors.favoriteBlue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CustomRaisedButton(
              onTap: controller.buyNow,
              text: 'Buy now',
              bgColor: AppColors.favoriteBlue,
              textColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
