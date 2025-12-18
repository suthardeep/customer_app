import 'package:aavak_egs/data/mock_products.dart';
import 'package:aavak_egs/utils/extension.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:get/get.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onFavoriteToggle;
  final double borderRadius;
  final bool showDiscountInLine;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onFavoriteToggle,
    this.borderRadius = 6.0,
    this.showDiscountInLine = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(),
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap:
            onTap ??
            () {
              Get.toNamed(
                RouterUtils.productDetail,
                arguments: {'product': product},
              );
            },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_buildImageArea(context), _buildInfoArea(context)],
        ),
      ),
    );
  }

  Widget _buildImageArea(BuildContext context) {
    final placeholder = Container(
      decoration: BoxDecoration(
        color: AppColors.lightBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(borderRadius)),
      ),
      child: Center(
        child: Icon(Icons.image, color: AppColors.lightTextSecondary, size: 48),
      ),
    );

    final imageViewer = CachedNetworkImage(
      imageUrl: product.imageUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => placeholder,
      errorWidget: (context, url, error) => placeholder,
    );

    return SizedBox(
      height: 140,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.greyC6),
                borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.all(
                  Radius.circular(borderRadius - 1),
                ),
                child: imageViewer,
              ),
            ).paddingAll(2),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Obx(
              () => InkWell(
                onTap: product.isFavorite.toggle,
                child: Icon(
                  product.isFavorite.value
                      ? Icons.favorite
                      : Icons.favorite_border,
                  size: 25,
                  color: product.isFavorite.value
                      ? AppColors.favoriteBlue
                      : AppColors.greyC6,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Obx(
              () => product.quantity.value == 0
                  ? Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      child: InkWell(
                        onTap: () => product.quantity.value = 1,
                        borderRadius: BorderRadius.circular(6),
                        splashColor: AppColors.cyanLight,
                        child: Ink(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.blue.shade100),
                          ),
                          child: Text(
                            'ADD',
                            style: TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: AppColors.favoriteBlue,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () {
                              if (product.quantity.value > 0) {
                                product.quantity.value--;
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                              child: Icon(
                                Icons.remove,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Text(
                              product.quantity.value.toString(),
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => product.quantity.value++,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                              child: Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoArea(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Earn ${product.earnPoints.toString().padLeft(2, '0')}',
                  style: TextStyle(fontSize: 11, color: Colors.blue),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.monetization_on,
                  size: 14,
                  color: Colors.amber,
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            product.brand,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            product.description,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          if (!showDiscountInLine) ...[
            Text(
              '${product.discountPercent}% OFF',
              style: const TextStyle(
                color: AppColors.deepTeal,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 2),
          ],
          if (product.isLimitedEdition) ...[
            Text(
              'Limited Edition',
              style: const TextStyle(
                color: AppColors.dangerPink,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 2),
          ],
          Row(
            children: [
              Text(
                '₹${product.price.toStringAsFixed(0)}',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              3.g,
              Text(
                '₹${product.mrp.toStringAsFixed(0)}',
                style: TextStyle(
                  decoration: TextDecoration.lineThrough,
                  decorationColor: AppColors.lightTextSecondary,
                  color: AppColors.lightTextSecondary,
                  fontSize: 12,
                ),
              ),
              4.g,
              if (showDiscountInLine)
                Text(
                  '${product.discountPercent}% OFF',
                  style: const TextStyle(
                    color: AppColors.deepTeal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Delivery by 5th Dec',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
