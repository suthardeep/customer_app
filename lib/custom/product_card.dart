import 'package:aavak_egs/custom/aavak_coin.dart';
import 'package:aavak_egs/models/product_model.dart';
import 'package:aavak_egs/modules/product/product_detail_arguments.dart';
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
              Get.toNamed(
                RouterUtils.productDetail,
                arguments: ProductDetailArguments.fromId(product.id),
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
            child: WishlistButton(productId: product.id, size: 28),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Obx(() {
              // Force reactive dependency on cart items by accessing rxItems
              // This ensures the widget rebuilds when cart changes
              final cartItems = CartService.instance.rxItems;
              cartItems.length; // Access to trigger reactivity

              // Check if any variant of this product is in the cart
              final cartItem = CartService.instance.findCartItemByProduct(
                product,
              );

              // Observe the cart item's quantity if it exists to ensure reactivity
              // Access quantity.value inside Obx so it's observed
              final displayedQty = cartItem != null
                  ? cartItem
                        .quantity
                        .value // This will trigger rebuild when quantity changes
                  : 0;

              if (displayedQty == 0) {
                // Check if out of stock
                final isOutOfStock = product.variants.isNotEmpty
                    ? product.variants.every((v) => v.quantity <= 0)
                    : false;

                if (isOutOfStock) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Text(
                      'Out of Stock',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  );
                }

                return Material(
                  color: AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(6),
                  child: InkWell(
                    onTap: () async {
                      // Check stock before adding
                      if (product.variants.isNotEmpty) {
                        final availableVariant = product.variants
                            .firstWhereOrNull((v) => v.quantity > 0);
                        if (availableVariant == null) {
                          return; // Out of stock, do nothing
                        }
                      }

                      // Add to cart with API sync - use first AVAILABLE variant if product has variants
                      // For products with variants, we need to add the specific variant
                      // For products without variants, use product ID
                      final variantId = product.variants.isNotEmpty
                          ? (product.variants
                                    .firstWhereOrNull((v) => v.quantity > 0)
                                    ?.id ??
                                product.variants.first.id)
                          : product.id;

                      await CartService.instance.addProductWithSync(
                        product,
                        quantity: 1,
                      );
                      // sync product observable with cart
                      final item = CartService.instance.findCartItemByVariantId(
                        variantId,
                      );
                      if (item != null) {
                        product.quantity.value = item.quantity.value;
                      } else {
                        product.quantity.value = 1;
                      }
                    },
                    borderRadius: BorderRadius.circular(6),
                    splashColor: AppColors.cyanLight,
                    child: Ink(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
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
                      onTap: () async {
                        // Decrease quantity with API sync
                        // Use the variant ID from the cart item (cartItem is already found above)
                        if (cartItem != null) {
                          await CartService.instance.adjustQuantityWithSync(
                            cartItem.variantId,
                            -1,
                          );
                          // sync product observable
                          final item = CartService.instance
                              .findCartItemByVariantId(cartItem.variantId);
                          if (item != null) {
                            product.quantity.value = item.quantity.value;
                          } else {
                            product.quantity.value = 0;
                          }
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Icon(
                          Icons.remove,
                          color: AppColors.white,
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
                        displayedQty.toString(),
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        // Increase quantity with API sync
                        // Use the variant ID from the cart item (cartItem is already found above)
                        if (cartItem != null) {
                          await CartService.instance.adjustQuantityWithSync(
                            cartItem.variantId,
                            1,
                            productSnapshot: product,
                          );
                          final item = CartService.instance
                              .findCartItemByVariantId(cartItem.variantId);
                          if (item != null) {
                            product.quantity.value = item.quantity.value;
                          } else {
                            product.quantity.value++;
                          }
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Icon(
                          Icons.add,
                          color: AppColors.white,
                          size: 16,
                        ),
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
