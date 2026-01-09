import 'package:aavak_egs/custom/aavak_coin.dart';
import 'package:aavak_egs/models/product_model.dart';
import 'package:aavak_egs/utils/extension.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/widgets/wishlist_button.dart';
import 'package:aavak_egs/services/cart_service.dart';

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
              Get.toNamed(RouterUtils.productDetail, arguments: {'product': product});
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
                borderRadius: BorderRadius.all(Radius.circular(borderRadius - 1)),
                child: imageViewer,
              ),
            ).paddingAll(2),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: WishlistButton(productId: product.id, size: 28),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Obx(() {
              // Prefer cart quantity if item exists in CartService, otherwise fall back to product.quantity
              final rxItems = CartService.instance.rxItems;
              int displayedQty = 0;
              try {
                final item = rxItems.firstWhere((e) => e.productId == product.id);
                displayedQty = item.quantity.value;
              } catch (_) {
                // If not in cart, show 0 to match global cart state
                displayedQty = 0;
              }

              if (displayedQty == 0) {
                return Material(
                  color: AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(6),
                  child: InkWell(
                    onTap: () {
                      CartService.instance.addProduct(product, quantity: 1);
                      // sync product observable with cart
                      try {
                        final item = CartService.instance.rxItems.firstWhere(
                          (e) => e.productId == product.id,
                        );
                        product.quantity.value = item.quantity.value;
                      } catch (_) {
                        product.quantity.value = 1;
                      }
                    },
                    borderRadius: BorderRadius.circular(6),
                    splashColor: AppColors.cyanLight,
                    child: Ink(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.info),
                      ),
                      child: Text(
                        'ADD',
                        style: TextStyle(
                          color: AppColors.info,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              }

              return Container(
                decoration: BoxDecoration(
                  color: AppColors.favoriteBlue,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () {
                        CartService.instance.adjustQuantity(product.id, -1);
                        // sync product observable
                        try {
                          final item = CartService.instance.rxItems.firstWhere(
                            (e) => e.productId == product.id,
                          );
                          product.quantity.value = item.quantity.value;
                        } catch (_) {
                          product.quantity.value = 0;
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        child: Icon(Icons.remove, color: AppColors.white, size: 16),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      child: Text(
                        displayedQty.toString(),
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        CartService.instance.adjustQuantity(
                          product.id,
                          1,
                          productSnapshot: product,
                        );
                        try {
                          final item = CartService.instance.rxItems.firstWhere(
                            (e) => e.productId == product.id,
                          );
                          product.quantity.value = item.quantity.value;
                        } catch (_) {
                          product.quantity.value++;
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        child: Icon(Icons.add, color: AppColors.white, size: 16),
                      ),
                    ),
                  ],
                ),
              );
            }),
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
              color: AppColors.chipSelected,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Earn ${product.earnPoints.toString().padLeft(2, '0')}',
                  style: TextStyle(fontSize: 11, color: AppColors.blue),
                ),
                const SizedBox(width: 6),
                AavakCoin(size: 12),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            product.title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            product.brand,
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
          if (product.tags.contains('limited')) ...[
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
            style: TextStyle(color: AppColors.lightTextSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
