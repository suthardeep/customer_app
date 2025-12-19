import 'package:aavak_egs/modules/product/widgets/review_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/product/product_detail_controller.dart';
import 'package:aavak_egs/services/catalog_service.dart';
import 'package:aavak_egs/models/catalog_models.dart';
import 'package:aavak_egs/modules/product/product_reviews_screen.dart';

class BenefitsRow extends StatelessWidget {
  const BenefitsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Delivery by ', style: TextStyle(fontSize: 12, color: Colors.black)),
            Text(
              'Tomorrow 9 am - 9 pm',
              style: TextStyle(
                fontSize: 12,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: const [
            _BenefitItem(icon: Icons.restore, label: '15 - Day\nReturn'),
            SizedBox(width: 12),
            _BenefitItem(icon: Icons.attach_money, label: 'Cash on\nDelivery'),
            SizedBox(width: 12),
            _BenefitItem(icon: Icons.verified, label: 'Top\nBrand'),
          ],
        ).paddingSymmetric(horizontal: 24, vertical: 12),
      ],
    );
  }
}

class QuantitySelector extends StatelessWidget {
  const QuantitySelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailController>();
    // Render as a card-like dropdown using PopupMenuButton (inline)
    return Obx(() {
      final qty = controller.quantity.value;
      return PopupMenuButton<int>(
        onSelected: (v) => controller.quantity.value = v,

        itemBuilder: (context) => List.generate(
          10,
          (i) => PopupMenuItem<int>(value: i + 1, child: Text('${i + 1}')),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                child: Text(
                  'Quantity : $qty',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, color: Colors.black),
            ],
          ),
        ),
      );
    });
  }
}

class ReviewsSection extends StatelessWidget {
  const ReviewsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailController>();
    // derive rating/count from mock data when available
    final List<ProductReview> reviewsForProduct = CatalogService.instance
        .getReviewsForProduct(controller.product.id);
    final double avgRating = reviewsForProduct.isNotEmpty
        ? reviewsForProduct.map((r) => r.rating).reduce((a, b) => a + b) /
              reviewsForProduct.length
        : controller.rating.value;
    final int totalReviews = reviewsForProduct.isNotEmpty
        ? reviewsForProduct.length
        : controller.totalReviews.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Customer Reviews',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => Get.to(() => const ProductReviewsScreen()),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ...List.generate(
                        5,
                        (index) => Icon(
                          index < avgRating.floor() ? Icons.star : Icons.star_border,
                          color: Colors.orange,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${avgRating.toStringAsFixed(1)} out of 5',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$totalReviews Global ratings',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => Get.to(() => const ProductReviewsScreen()),
              icon: const Icon(Icons.arrow_forward_ios, size: 16),
              color: Colors.black,
            ),
          ],
        ),

        const SizedBox(height: 16),
        const Text(
          'Customers photo & Videos',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        // Use thumbnails from mock reviews when available
        Builder(
          builder: (context) {
            final controller = Get.find<ProductDetailController>();
            final List<ProductReview> reviews = CatalogService.instance
                .getReviewsForProduct(controller.product.id);
            final thumbs = reviews.expand((r) => r.mediaUrls).toList();
            return SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: thumbs.isNotEmpty ? thumbs.length : 4,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final url = thumbs.isNotEmpty
                      ? thumbs[index]
                      : controller.product.imageUrl;
                  return Container(
                    width: 120,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey[200],
                      image: DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
                    ),
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(height: 12),

        // Reviews list (from mockProductReviews if available)
        Builder(
          builder: (context) {
            final controller = Get.find<ProductDetailController>();
            final List<ProductReview> reviews = CatalogService.instance
                .getReviewsForProduct(controller.product.id);
            final List<ProductReview> items = reviews.isNotEmpty
                ? reviews
                : [
                    ProductReview(
                      id: 'fallback',
                      productId: controller.product.id,
                      author: 'John Deo',
                      rating: 5,
                      date: DateTime(2025, 10, 12),
                      title: 'Title: Exceeded my expectations!',
                      body:
                          'I recently purchased this product and couldn\'t be happier. The quality is excellent — sturdy materials, sleek design, and it performs exactly as advertised.',
                      mediaUrls: [controller.product.imageUrl],
                    ),
                  ];

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, idx) {
                final r = items[idx];
                return ReviewCard(
                  name: r.author,
                  rating: r.rating,
                  date:
                      '${r.date.year}-${r.date.month.toString().padLeft(2, '0')}-${r.date.day.toString().padLeft(2, '0')}',
                  title: r.title,
                  body: r.body,
                  imageUrl: r.mediaUrls.isNotEmpty ? r.mediaUrls.first : null,
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _BenefitItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _BenefitItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Color(0xffEFDFFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Color(0xffDAA9FF)),
          ),
          child: Icon(icon, color: Color(0xff6F1DAE), size: 18),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: Colors.black,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
