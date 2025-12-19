import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/custom/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/product/product_detail_controller.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/modules/product/widgets/review_card.dart';
import 'package:aavak_egs/services/catalog_service.dart';
import 'package:aavak_egs/models/catalog_models.dart';

class ProductReviewsScreen extends StatelessWidget {
  const ProductReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailController>();

    // prefer CatalogService reviews for the current product
    final List<ProductReview> reviewsForProduct = CatalogService.instance
        .getReviewsForProduct(controller.product.id);
    // fallback customer images use the current product image when reviews have no media
    final reviews = reviewsForProduct.isNotEmpty
        ? reviewsForProduct
        : [
            ProductReview(
              id: 'sample1',
              productId: controller.product.id,
              author: 'Guest',
              rating: 4,
              date: DateTime.now(),
              title: 'Nice product',
              body: 'This is a sample fallback review.',
              mediaUrls: [controller.product.imageUrl],
            ),
          ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: SimpleAppBar(title: 'Reviews', showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Customer Reviews',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),

            // Stars and score inline
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  children: List.generate(
                    5,
                    (i) => Icon(
                      i < controller.rating.value
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: Colors.orange,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  controller.rating.value.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                '${controller.totalReviews.value} Global Rating Overview',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: Icon(Icons.edit, color: AppColors.brandPrimary),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Write a review',
                    style: TextStyle(color: AppColors.brandPrimary),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.brandPrimary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Rating breakdown with proportional bars
            Builder(
              builder: (context) {
                final breakdown = {5: 1254, 4: 1004, 3: 876, 2: 120, 1: 4};
                final total = breakdown.values.fold<int>(0, (p, e) => p + e);
                return Column(
                  children: breakdown.entries.map((entry) {
                    final level = entry.key;
                    final count = entry.value;
                    final fraction = total > 0 ? count / total : 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: Row(
                              children: [
                                Icon(Icons.star_rounded, color: Colors.orange, size: 20),
                                CustomText(text: '$level ', fontSize: 12),
                                CustomText(text: '($count)', fontSize: 10),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Stack(
                              children: [
                                Container(
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                FractionallySizedBox(
                                  widthFactor: fraction,
                                  child: Container(
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: Colors.orange,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 16),

            // reviews list
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reviews.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final ProductReview r = reviews[idx];
                final String name = r.author;
                final int rating = r.rating;
                final String date = r.date.toIso8601String().split('T').first;
                final String title = r.title;
                final String body = r.body;
                // prefer review media; otherwise use product image (working URL from mock products)
                final String? imageUrl = r.mediaUrls.isNotEmpty
                    ? r.mediaUrls.first
                    : controller.product.imageUrl;

                return ReviewCard(
                  name: name,
                  rating: rating,
                  date: date,
                  title: title,
                  body: body,
                  imageUrl: imageUrl,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
