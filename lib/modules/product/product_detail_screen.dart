import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/models/product_model.dart';
import 'package:aavak_egs/widgets/api_future.dart';
import 'package:aavak_egs/widgets/wishlist_button.dart';
import 'package:aavak_egs/modules/product/widgets/variant_selector.dart';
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
        titleWidget: const Text('Product Details', style: TextStyle(color: Colors.black)),
        showBack: true,
        actions: [
          Obx(
            () => controller.productRes.value.status != ApiStatus.success
                ? const SizedBox.shrink()
                : WishlistButton(productId: controller.product.id, size: 28),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.share),
            color: Colors.black,
          ),
        ],
      ),
      body: ApiFuture<Product>(
        rxValue: controller.productRes,
        onRetryTap: controller.retryLoadProduct,
        widget: () => Column(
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
                          const ColorVariantSelector(),
                          const SizedBox(height: 16),
                          const SizeVariantSelector(),
                          const SizedBox(height: 16),
                          const SelectedVariantInfo(),
                          const SizedBox(height: 16),
                          const OffersAffiliateSection(),
                          const SizedBox(height: 16),
                          const BenefitsRow(),
                          const SizedBox(height: 16),
                          const QuantitySelector(),
                          const SizedBox(height: 16),
                          CustomRaisedButton(
                            onTap: controller.createAffiliate,
                            text: 'Create Affiliate',
                            isFilled: false,
                            bgBorderColor: AppColors.favoriteBlue,
                            textColor: AppColors.favoriteBlue,
                          ),
                          const SizedBox(height: 16),
                          _buildDeliveryInfo(),
                          const SizedBox(height: 16),
                          const ProductDescriptionCard(),
                          const SizedBox(height: 16),
                          const SellerDetailsCard(),
                          const SizedBox(height: 16),
                          const ProductDetailFeatured(),
                          const ReviewsSection(),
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
      ),
    );
  }

  Widget _buildDeliveryInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFDFFC),
        border: Border.all(color: const Color(0xFFDAA9FF)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Delivery by Tomorrow',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 4),
                Text(
                  'to 382424, Ahmedabad',
                  style: TextStyle(color: AppColors.grayAA, fontSize: 12),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text(
              'Change',
              style: TextStyle(color: Color(0xff6F1DAE), fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
