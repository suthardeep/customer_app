import 'package:flutter/material.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/custom/product_card.dart';
import 'package:aavak_egs/data/mock_products.dart';

class ProductDetailFeatured extends StatelessWidget {
  const ProductDetailFeatured({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        _buildHeaderWithAction('Featured Campaigns'),
        const SizedBox(height: 12),
        _buildFeaturedCampaignsList(),
        const SizedBox(height: 16),
        _buildFeaturedProductSection(),
      ],
    );
  }

  Widget _buildHeaderWithAction(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.black),
        ],
      ),
    );
  }

  Widget _buildFeaturedCampaignsList() {
    return SizedBox(
      height: 140,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 0),
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (_, index) {
          return Container(
            width: 260,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.deepOrange,
              image: DecorationImage(
                image: NetworkImage("https://picsum.photos/260/140?image=${12 + index}"),
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeaturedProductSection() {
    return Container(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 0.0),
            child: Text(
              'Featured Product',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 310,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              scrollDirection: Axis.horizontal,
              itemCount: mockProducts.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (_, index) {
                return SizedBox(
                  width: 160,
                  child: ProductCard(
                    product: mockProducts[index],
                    showDiscountInLine: false,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
