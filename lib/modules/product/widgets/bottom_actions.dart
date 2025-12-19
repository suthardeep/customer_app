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
    return Obx(() {
      final inCart = controller.inCart.value;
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
        child: inCart
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${controller.quantity.value} unit',
                              style: TextStyle(color: AppColors.grayAA, fontSize: 12),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  '₹${controller.currentPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '₹${controller.currentMrp.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.grayAA,
                                    decorationColor: AppColors.grayAA,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${controller.discountPercent}% off',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.brandPrimary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: controller.decrementQuantity,
                              icon: const Icon(Icons.remove, color: Colors.white),
                              constraints: const BoxConstraints(),
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                            ),
                            Obx(
                              () => Text(
                                '${controller.quantity.value}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: controller.incrementQuantity,
                              icon: const Icon(Icons.add, color: Colors.white),
                              constraints: const BoxConstraints(),
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomRaisedButton(
                    onTap: () {},
                    bgColor: AppColors.brandPrimary,
                    textColor: Colors.white,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.shopping_bag_outlined, size: 20, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'Add to cart',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: CustomRaisedButton(
                      onTap: controller.addToCart,
                      text: 'Add to cart',
                      bgColor: Colors.white,
                      textColor: AppColors.brandPrimary,
                      bgBorderColor: AppColors.brandPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomRaisedButton(
                      onTap: controller.buyNow,
                      text: 'Buy now',
                      bgColor: AppColors.brandPrimary,
                      textColor: Colors.white,
                    ),
                  ),
                ],
              ),
      );
    });
  }
}
