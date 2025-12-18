import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/product/product_detail_controller.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/modules/product/widgets/product_detail_parts.dart';

class ProductDetailScreen extends GetView<ProductDetailController> {
  const ProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // controller accessed inside sub-widgets via Get.find
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: SimpleAppBar(
        titleWidget: const Text(
          'Product Details',
          style: TextStyle(color: Colors.black),
        ),
        showBack: true,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.favorite_border),
            color: Colors.black,
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.share),
            color: Colors.black,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ImageCarousel(),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const HeaderSection(),
                        const SizedBox(height: 16),
                        const _ColorSelection(),
                        const SizedBox(height: 16),
                        const SizeSelector(),
                        const SizedBox(height: 16),
                        const OffersAffiliateSection(),
                        const SizedBox(height: 16),
                        const QuantitySelector(),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: controller.createAffiliate,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: AppColors.favoriteBlue,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Create Affiliate',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.favoriteBlue,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDeliveryInfo(),
                        const SizedBox(height: 16),
                        const ProductDescriptionCard(),
                        const SizedBox(height: 16),
                        const SellerDetailsCard(),
                        const SizedBox(height: 16),
                        const ReviewsSection(),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const BottomActions(),
        ],
      ),
    );
  }

  Widget _buildDeliveryInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF6C4CE4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_shipping_outlined,
            size: 20,
            color: Colors.white,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Delivery by Tomorrow',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Pincode 560001 • Bengaluru',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text(
              'Change',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorSelection extends StatelessWidget {
  const _ColorSelection();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Color',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          return Row(
            children: List.generate(controller.colors.length, (index) {
              return GestureDetector(
                onTap: () => controller.selectColor(index),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: controller.selectedColorIndex.value == index
                          ? AppColors.favoriteBlue
                          : Colors.grey[300]!,
                      width: controller.selectedColorIndex.value == index
                          ? 2
                          : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[100],
                  ),
                  child: Center(
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _getColorFromName(controller.colors[index]),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              );
            }),
          );
        }),
      ],
    );
  }

  Color _getColorFromName(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'white':
        return Colors.white;
      case 'beige':
        return const Color(0xFFF5F5DC);
      case 'pink':
        return Colors.pink[100]!;
      case 'blue':
        return Colors.blue[100]!;
      default:
        return Colors.grey;
    }
  }
}
