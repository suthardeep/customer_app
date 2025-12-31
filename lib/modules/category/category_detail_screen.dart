import 'package:aavak_egs/custom/category_card.dart';
import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/custom/filter_bar.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/category/category_detail_controller.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class CategoryDetailScreen extends GetView<CategoryDetailController> {
  const CategoryDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: AppColors.lightSurface,
        appBar: SimpleAppBar(
          titleWidget: Text(
            "Category",
            style: const TextStyle(color: AppColors.lightText),
          ),

          showBack: true,
          actions: [
            IconButton(
              onPressed: () {
                Get.toNamed(RouterUtils.wishlist);
              },
              icon: Icon(Icons.favorite_border_rounded),
              color: AppColors.lightText,
            ),
            IconButton(
              onPressed: () {
                Get.toNamed(RouterUtils.searchScreen);
              },
              icon: const Icon(Icons.search),
              color: AppColors.lightText,
            ),
          ],
        ),
        body: Row(
          children: [
            // Left rail: categories
            Container(
              width: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.horizontal(right: Radius.circular(12)),
                color: AppColors.leftRailBackground,
              ),
              child: ListView.builder(
                itemCount: controller.categories.length,
                itemBuilder: (context, index) {
                  final cat = controller.categories[index];
                  return Obx(
                    () => CategoryCard(
                      key: GlobalObjectKey(controller.categories[index].name),
                      title: cat.name,
                      imageUrl: cat.imageUrl,
                      icon: cat.icon,
                      size: 80,
                      isSelected: controller.selectedCategoryIndex.value == index,
                      onlyShowTopBorder: true,
                      onTap: () {
                        if (controller.selectedCategoryIndex.value != index) {
                          controller.selectCategoryByIndex(index);
                        }
                      },
                    ).paddingAll(8),
                  );
                },
              ),
            ),
            // Right: subcategories and products
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0, top: 8.0, right: 8.0),
                child: ListView(
                  children: [
                    Obx(
                      () => Text(
                        controller.currentCategory.name,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Filter bar inserted here
                    FilterBar(
                      onApply: (filters) {
                        // For now, just log or handle applied filters as needed
                        // You can wire this to controller to actually filter products
                        debugPrint('Applied filters: $filters');
                      },
                    ),
                    const SizedBox(height: 8),
                    // Products grid (subcategories) — rebuild when subCategories change
                    Obx(
                      () => GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: controller.subCategories.length,
                        itemBuilder: (context, idx) {
                          final prod = controller.subCategories[idx];
                          return Obx(
                            () => SubCategoryCard(
                              title: prod.name,
                              imageUrl: prod.imageUrl,
                              borderRadius: 12,
                              isSelected: prod.isSelected.value,
                              onTap: () => controller.openSubCategory(idx),
                            ),
                          );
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
