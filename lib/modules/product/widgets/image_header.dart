import 'package:aavak_egs/custom/aavak_coin.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/utils/extension.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/product/product_detail_controller.dart';
// no AppColors needed here

class ImageCarousel extends StatelessWidget {
  const ImageCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailController>();
    return SizedBox(
      height: 300,
      width: double.infinity,
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: controller.pageController,
              itemCount: controller.images.length,
              onPageChanged: (idx) => controller.currentImageIndex.value = idx,
              itemBuilder: (context, index) {
                final img = controller.images[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      color: AppColors.lightBackground,
                      child: CachedNetworkImage(
                        imageUrl: img,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (context, url) =>
                            Container(color: AppColors.lightBackground),
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.lightBackground,
                          child: Icon(Icons.image, color: AppColors.lightTextSecondary),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          5.g,
          Obx(() {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(controller.images.length, (i) {
                final active = controller.currentImageIndex.value == i;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 8 : 6,
                  height: active ? 8 : 6,
                  decoration: BoxDecoration(
                    color: active ? const Color(0xFF450074) : AppColors.borderBB,
                    shape: BoxShape.circle,
                  ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }
}

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          controller.product.title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 4),
        Text('1 x 25 Pulls', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 8),
        Obx(
          () => Row(
            children: [
              Text(
                '₹${controller.currentPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  Text('MRP ', style: TextStyle(fontSize: 14, color: AppColors.grayAA)),
                  Text(
                    '₹${controller.currentMrp.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 14,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: AppColors.grayAA,
                      color: AppColors.grayAA,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Text(
                'Save ₹${controller.discountPercent}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.greenSaveColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => Row(
            children: [
              ...List.generate(
                5,
                (index) => Icon(
                  index < controller.rating.value.floor()
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: index < controller.rating.value.floor()
                      ? Colors.orange
                      : AppColors.grayAA,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(${controller.totalReviews.value})',
                style: TextStyle(fontSize: 12, color: AppColors.grayAA),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: const Color(0xFF9427E8)),
              color: const Color(0xFFF4E9FD),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AavakCoin(size: 16),
                const SizedBox(width: 6),
                Text(
                  '${controller.currentEarnCoins} coins',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xff59178B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
