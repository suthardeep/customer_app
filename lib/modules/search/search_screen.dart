import 'package:aavak_egs/custom/custom_text_field.dart';
import 'package:aavak_egs/custom/filter_bar.dart';
import 'package:aavak_egs/custom/product_card.dart';
import 'package:aavak_egs/models/autocomplete_suggestion.dart';
import 'package:aavak_egs/services/api/product_api_service.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/widgets/api_future.dart';
import 'package:aavak_egs/widgets/shimmer_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
                  // Handled by controller listener
                },
                action: TextInputAction.search,
                onEditingComplete: () {
                  controller.onSearchSubmitted(
                    controller.searchTextController.text,
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.showSearchResults.value) {
            return _buildSearchResults();
          } else {
            return _buildDefaultView();
          }
        }),
      ),
    );
  }

  Widget _buildDefaultView() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Autocomplete suggestions
            Obx(() {
              if (controller.autocompleteSuggestions.isNotEmpty) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Suggestions',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...controller.autocompleteSuggestions.map((suggestion) {
                      return _buildSuggestionItem(suggestion);
                    }),
                    const SizedBox(height: 16),
                  ],
                );
              }
              return const SizedBox.shrink();
            }),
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
    );
  }

  Widget _buildSuggestionItem(AutocompleteSuggestion suggestion) {
    return InkWell(
      onTap: () => controller.onSuggestionTap(suggestion),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.borderEE),
        ),
        child: Row(
          children: [
            if (suggestion.productImage.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: CachedNetworkImage(
                  imageUrl: suggestion.productImage,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      Container(width: 50, height: 50, color: Colors.grey[200]),
                  errorWidget: (context, url, error) => Container(
                    width: 50,
                    height: 50,
                    color: Colors.grey[200],
                    child: const Icon(Icons.image, color: Colors.grey),
                  ),
                ),
              ),
            if (suggestion.productImage.isNotEmpty) const SizedBox(width: 12),
            Expanded(
              child: Text(
                suggestion.keyword,
                style: const TextStyle(fontSize: 14),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, top: 8.0, right: 16.0),
      child: Column(
        children: [
          // Search query header
          Obx(() {
            if (controller.currentQuery.value.isNotEmpty) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Search results for "${controller.currentQuery.value}"',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    TextButton(
                      onPressed: controller.clearSearch,
                      child: const Text(
                        'Clear',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          // Filter bar
          FilterBar(onApply: (filters) {}),
          const SizedBox(height: 8),
          // Products grid
          Expanded(
            child: ApiFuture<ProductListResponse>(
              rxValue: controller.searchResultsRes,
              onRetryTap: () =>
                  controller.performSearch(controller.currentQuery.value),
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
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.43,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: controller.searchProducts.length,
                itemBuilder: (context, index) {
                  return ProductCard(product: controller.searchProducts[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentlySearched() {
    return Obx(() {
      if (controller.recentSearches.isEmpty) {
        return const SizedBox.shrink();
      }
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
                child: const Text(
                  'Clear All',
                  style: TextStyle(color: Colors.red),
                ),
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
                    controller.performSearch(s);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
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
      if (controller.recentlyViewed.isEmpty) {
        return const SizedBox.shrink();
      }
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
      if (trendingList.isEmpty) {
        return const SizedBox.shrink();
      }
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
              itemCount: trendingList.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final p = trendingList[index];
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

class _ProductGridShimmer extends StatelessWidget {
  const _ProductGridShimmer();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.43,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 6,
      itemBuilder: (context, index) =>
          const ShimmerBox(borderRadius: 12, height: 350),
    );
  }
}
