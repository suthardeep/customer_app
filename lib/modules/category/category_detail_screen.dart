import 'package:aavak_egs/custom/category_card.dart';
import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/custom/filter_bar.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/widgets/pagination_with_grid_view.dart';
import 'package:aavak_egs/widgets/shimmer_widget.dart';
import 'package:aavak_egs/models/subcategory.dart';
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
          titleWidget: const Text(
            'Category',
            style: TextStyle(color: AppColors.lightText),
          ),
          showBack: true,
          actions: [
            IconButton(
              onPressed: () {
                Get.toNamed(RouterUtils.wishlist);
              },
              icon: const Icon(Icons.favorite_border_rounded),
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
            // Left rail: categories with pagination
            Container(
              width: 100,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.horizontal(right: Radius.circular(12)),
                color: AppColors.leftRailBackground,
              ),
              child: Obx(() {
                final isInitialLoading =
                    controller.isLoadingCategories.value && controller.categories.isEmpty;

                if (isInitialLoading) {
                  return const _RailShimmerList();
                }

                final itemCount =
                    controller.categories.length +
                    (controller.hasMoreCategories.value ? 1 : 0);

                return NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    // Load more when user scrolls near the bottom
                    if (scrollInfo.metrics.pixels >=
                            scrollInfo.metrics.maxScrollExtent - 50 &&
                        !controller.isLoadingCategories.value &&
                        controller.hasMoreCategories.value) {
                      controller.loadMoreCategories();
                    }
                    return false;
                  },
                  child: ListView.builder(
                    itemCount: itemCount,
                    itemBuilder: (context, index) {
                      // Show loading shimmer at the end
                      if (index == controller.categories.length) {
                        return const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: _RailShimmerTile(),
                        );
                      }

                      final cat = controller.categories[index];
                      final keyStr = controller.categoryKey(index);
                      return Obx(
                        () => CategoryCard(
                          key: keyStr.isNotEmpty
                              ? ValueKey(keyStr)
                              : ValueKey('cat-$index'),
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
                );
              }),
            ),
            // Right: subcategories and products
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0, top: 8.0, right: 8.0),
                child: ListView(
                  children: [
                    Obx(() {
                      final cat = controller.currentCategory;
                      if (cat == null) {
                        return SizedBox();
                      }

                      return Text(
                        cat.name,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }),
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
                    Obx(() {
                      final isInitialLoading =
                          controller.isLoadingCategories.value &&
                          controller.categories.isEmpty;

                      if (isInitialLoading) {
                        return const _SubCategoryGridShimmer();
                      }
                      return PaginationWithGridView<SubCategory>(
                        itemCount: controller.subCategories.length,
                        pageLimit: 50,
                        finishPagination: true,
                        dataList: controller.subCategories,
                        headerWidgets: const [],
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        loadingView: () => const _SubCategoryGridShimmer(),
                        itemView: (subcat) {
                          final idx = controller.subCategories.indexOf(subcat);
                          return Obx(
                            () => SubCategoryCard(
                              title: subcat.name,
                              imageUrl: subcat.imageUrl,
                              borderRadius: 12,
                              isSelected: subcat.isSelected.value,
                              onTap: () => controller.openSubCategory(idx),
                            ),
                          );
                        },
                      );
                    }),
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

class _RailShimmerList extends StatelessWidget {
  const _RailShimmerList();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 12,
      itemBuilder: (context, index) =>
          const Padding(padding: EdgeInsets.all(12.0), child: _RailShimmerTile()),
    );
  }
}

class _RailShimmerTile extends StatelessWidget {
  const _RailShimmerTile();

  @override
  Widget build(BuildContext context) {
    return const ShimmerBox(width: 80, height: 80, borderRadius: 12);
  }
}

class _SubCategoryGridShimmer extends StatelessWidget {
  const _SubCategoryGridShimmer();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 12,
      itemBuilder: (context, index) => const ShimmerBox(borderRadius: 12, height: 170),
    );
  }
}
