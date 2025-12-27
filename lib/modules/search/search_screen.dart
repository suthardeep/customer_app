import 'package:aavak_egs/custom/custom_text_field.dart';
import 'package:aavak_egs/custom/filter_bar.dart';
import 'package:aavak_egs/custom/product_card.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/search/search_controller.dart';

class SearchScreen extends GetView<SearchScreenController> {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        surfaceTintColor: Colors.white,
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Expanded(
              child: CustomTextField(
                label: null,
                textEditingController: controller.searchTextController,
                hintText: 'Search for "Diwali Gifts"',
                prefixWidget: InkWell(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: const Padding(
                    padding: EdgeInsets.only(left: 15.0),
                    child: Icon(Icons.arrow_back_ios_new, size: 16),
                  ),
                ),
                suffixIcon: Icon(Icons.mic_none),
                textColor: Colors.black,
                borderColor: Colors.grey,
                onChanged: (v) {
                  // keep query in recent list when user submits or when needed
                },
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FilterBar(),
                const SizedBox(height: 12),
                _buildRecentlySearched(),
                const SizedBox(height: 18),
                _buildRecentlyViewed(),
                const SizedBox(height: 18),
                _buildTrendingProducts(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentlySearched() {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recently Searched',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: controller.clearRecentSearches,
                child: const Text('Clear All', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            children: List.generate(controller.recentSearches.length, (index) {
              final s = controller.recentSearches[index];
              return Padding(
                padding: const EdgeInsets.only(right: 8.0, bottom: 8.0),
                child: GestureDetector(
                  onTap: () {
                    controller.searchTextController.text = s;
                    controller.addRecentSearch(s);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.borderEE),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.history, size: 16, color: Colors.grey),
                        const SizedBox(width: 8),
                        Text(s, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      );
    });
  }

  Widget _buildRecentlyViewed() {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Recently Viewed',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text('See All', style: TextStyle(color: Colors.blue)),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 320,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.recentlyViewed.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final p = controller.recentlyViewed[index];
                return SizedBox(
                  width: 160,
                  child: ProductCard(product: p, showDiscountInLine: false),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildTrendingProducts() {
    return Obx(() {
      final trendingList = controller.trending;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Trending Products',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text('See All', style: TextStyle(color: Colors.blue)),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 320,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: trendingList.isEmpty
                  ? (controller.recentlyViewed.length)
                  : trendingList.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final p = trendingList.isEmpty
                    ? controller.recentlyViewed[index %
                          (controller.recentlyViewed.isEmpty
                              ? 1
                              : controller.recentlyViewed.length)]
                    : trendingList[index];
                return SizedBox(
                  width: 160,
                  child: ProductCard(product: p, showDiscountInLine: false),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}
