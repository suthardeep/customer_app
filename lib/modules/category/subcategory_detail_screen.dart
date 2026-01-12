import 'package:aavak_egs/custom/category_card.dart';
import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/custom/filter_bar.dart';
import 'package:aavak_egs/custom/product_card.dart';
import 'package:aavak_egs/widgets/shimmer_widget.dart';
import 'package:aavak_egs/modules/category/subcategory_detail_controller.dart';
import 'package:aavak_egs/services/api/product_api_service.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/widgets/api_future.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SubCategoryDetailScreen extends GetView<SubCategoryDetailController> {
  const SubCategoryDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: SimpleAppBar(
          titleWidget: Text("All Products", style: const TextStyle(color: Colors.black)),
          showBack: true,
          actions: [
            IconButton(
              onPressed: () {
                Get.toNamed(RouterUtils.wishlist);
              },
              icon: Icon(Icons.favorite_border_rounded),
              color: Colors.black,
            ),
            IconButton(
              onPressed: () {
                Get.toNamed(RouterUtils.searchScreen);
              },
              icon: const Icon(Icons.search),
              color: Colors.black,
            ),
          ],
        ),
        body: Row(
          children: [
            // Left rail: categories (visual parity with CategoryDetailScreen)
            Container(
              width: 100,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(12)),
                color: AppColors.leftRailBackground,
              ),
              child: Obx(
                () => ListView.builder(
                  controller: controller.leftRailScrollController,
                  itemCount: controller.subCategories.length,
                  itemBuilder: (context, index) {
                    final sub = controller.subCategories[index];
                    final keyStr = controller.subcategoryKey(index);
                    return Obx(
                      () => CategoryCard(
                        key: keyStr.isNotEmpty
                            ? ValueKey(keyStr)
                            : ValueKey('sub-$index'),
                        title: sub.name,
                        imageUrl: sub.imageUrl,
                        icon: null,
                        size: 80,
                        isSelected: controller.selectedIndex.value == index,
                        onlyShowTopBorder: true,
                        onTap: () => controller.selectSubCategory(index),
                      ).paddingAll(8),
                    );
                  },
                ),
              ),
            ),
            // Right: content area with filter bar + products
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0, top: 8.0, right: 8.0),
                child: ListView(
                  children: [
                    // Title
                    Obx(
                      () => Text(
                        controller.title.value,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Filter bar
                    FilterBar(onApply: (filters) => controller.applyFilters(filters)),
                    const SizedBox(height: 8),
                    // Products grid
                    ApiFuture<ProductListResponse>(
                      rxValue: controller.productsRes,
                      onRetryTap: controller.loadProducts,
                      loadingView: () => const _ProductGridShimmer(),
                      emptyView: () {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32.0),
                            child: Text(
                              'No products found',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        );
                      },
                      widget: () => GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.43,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: controller.products.length,
                        itemBuilder: (context, index) {
                          return ProductCard(product: controller.products[index]);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductGridShimmer extends StatelessWidget {
  const _ProductGridShimmer();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 8,
      itemBuilder: (context, index) => const ShimmerBox(borderRadius: 12, height: 350),
    );
  }
}
