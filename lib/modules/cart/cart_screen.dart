import 'package:aavak_egs/const/asset_const.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/utils/extension.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/models/cart_item.dart';
import 'package:aavak_egs/custom/custom_text.dart';

import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/custom/aavak_coin.dart';
import 'package:aavak_egs/custom/coin_balance_badge.dart';
import 'package:aavak_egs/modules/home/home_controller.dart';
import 'package:aavak_egs/modules/cart/cart_controller.dart';
import 'package:aavak_egs/modules/cart/widgets/bottom_pay_bar.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CartController());
    final home = Get.find<HomeController>();
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: SimpleAppBar(
        title: 'Checkout',
        showBack: true,
        showBottomDivider: true,
        actions: [
          Obx(
            () => Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: CoinBalanceBadge(
                label: controller.earningCoins.value.toString(),
                onTap: () {},
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        // Show loading indicator while fetching cart
        if (controller.isLoading.value && !controller.isBuyNowMode.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // In buy-now mode, use buy-now items
        if (controller.isBuyNowMode.value) {
          final buyNowItems = controller.buyNowItems;
          if (buyNowItems.isEmpty) {
            return const Center(child: CustomText(text: 'Your cart is empty'));
          }

          return ListView(
            children: [
              _buildDeliveryHeader(home),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: buyNowItems.length,
                separatorBuilder: (_, __) =>
                    const Divider(color: AppColors.borderEE),
                itemBuilder: (context, index) =>
                    _buildServerCartItem(buyNowItems[index], controller),
              ),
              16.g,
              _buildApplyCoupon(),
              16.g,
              _buildPriceSummary(controller),
              _buildCoinsBanner(controller),
            ],
          );
        }

        // Use server cart items if available, otherwise fallback to local cart
        final hasServerCart = controller.serverItems.isNotEmpty;
        final serverItems = controller.serverItems;
        final localItems = controller.items;

        if (!hasServerCart && localItems.isEmpty) {
          return const Center(child: CustomText(text: 'Your cart is empty'));
        }

        return ListView(
          children: [
            _buildDeliveryHeader(home),
            // Show server cart items if available
            if (hasServerCart)
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: serverItems.length,
                separatorBuilder: (_, __) =>
                    const Divider(color: AppColors.borderEE),
                itemBuilder: (context, index) =>
                    _buildServerCartItem(serverItems[index], controller),
              )
            else
              // Fallback to local cart items
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: localItems.length,
                separatorBuilder: (_, __) =>
                    const Divider(color: AppColors.borderEE),
                itemBuilder: (context, index) =>
                    _buildCartItem(localItems[index], controller),
              ),
            16.g,
            _buildApplyCoupon(),
            16.g,
            _buildPriceSummary(controller),
            _buildCoinsBanner(controller),
          ],
        );
      }),
      bottomNavigationBar: BottomPayBar(controller: controller),
    );
  }

  Widget _buildDeliveryHeader(HomeController home) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFEFDFFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFDAA9FF)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      CustomText(
                        text: 'Delivery by Thur 30 oct, 2025',
                        fontWeight: FontWeight.w600,
                      ),
                    ],
                  ),
                  4.g,
                  Obx(() {
                    final idx = home.selectedAddressIndex.value;
                    final addr = home.addresses.isNotEmpty
                        ? home.addresses[idx]
                        : null;
                    final subline = addr != null
                        ? 'to ${addr.pincode}, ${addr.city}'
                        : 'Select delivery address';
                    return Text(
                      subline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xff707070),
                      ),
                    );
                  }),
                ],
              ),
            ),
            TextButton(
              onPressed: () => home.openLocationBottomSheet(),
              child: CustomText(
                text: 'Change',
                color: Color(0xFF6F1DAE),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(CartItemModel item, CartController controller) {
    return GestureDetector(
      onTap: () => controller.openProductDetail(item.variantId),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 72,
                height: 72,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E5EA)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: item.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        Container(color: AppColors.lightBackground),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.lightBackground,
                      child: Icon(
                        Icons.image,
                        color: AppColors.lightTextSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${item.quantity.value > 1 ? '${item.quantity.value}x' : ''}1 pcs',
                            style: const TextStyle(
                              color: AppColors.grayAA,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4E9FD),
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: const Color(0xFF9427E8),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                AavakCoin(size: 14),
                                SizedBox(width: 6),
                                Text(
                                  '30 Coins',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF59178B),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    CustomText(
                      text: '₹${item.priceValue.toStringAsFixed(2)}',
                      fontWeight: FontWeight.bold,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Align(
                alignment: Alignment.center,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.brandPrimary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () {
                          if (item.quantity.value > 1) {
                            controller.adjustQuantity(item.variantId, -1);
                          } else {
                            controller.removeItem(item.variantId);
                          }
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 5.0,
                            vertical: 8.0,
                          ),
                          child: Icon(
                            Icons.remove,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Obx(
                        () => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: Text(
                            '${item.quantity.value}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () =>
                            controller.adjustQuantity(item.variantId, 1),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 5.0,
                            vertical: 8.0,
                          ),
                          child: Icon(Icons.add, size: 18, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build cart item from server cart data
  Widget _buildServerCartItem(CartItemModel item, CartController controller) {
    return GestureDetector(
      onTap: () {
        // TODO: Navigate to product detail using product ID from variant
        // controller.openProductDetail(item.variantId);
      },
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 72,
                height: 72,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E5EA)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: item.productImage != null
                      ? CachedNetworkImage(
                          imageUrl: item.productImage!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              Container(color: AppColors.lightBackground),
                          errorWidget: (context, url, error) => Container(
                            color: AppColors.lightBackground,
                            child: Icon(
                              Icons.image,
                              color: AppColors.lightTextSecondary,
                            ),
                          ),
                        )
                      : Container(
                          color: AppColors.lightBackground,
                          child: Icon(
                            Icons.image,
                            color: AppColors.lightTextSecondary,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.productName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${item.quantity > 1 ? '${item.quantity}x' : ''}1 pcs',
                            style: const TextStyle(
                              color: AppColors.grayAA,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Stock status
                          if (!item.inStock)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: Colors.red),
                              ),
                              child: const Text(
                                'Out of Stock',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4E9FD),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: const Color(0xFF9427E8),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const AavakCoin(size: 14),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${item.earnCoins} Coins',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF59178B),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    CustomText(
                      text: '₹${item.subtotal.toStringAsFixed(2)}',
                      fontWeight: FontWeight.bold,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Align(
                alignment: Alignment.center,
                child: Container(
                  decoration: BoxDecoration(
                    color: item.inStock ? AppColors.brandPrimary : Colors.grey,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: item.inStock
                            ? () {
                                if (item.quantity > 1) {
                                  controller.updateServerCartItemQuantity(
                                    item.id,
                                    item.quantity.value - 1,
                                  );
                                } else {
                                  controller.removeServerCartItem(item.id);
                                }
                              }
                            : null,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 5.0,
                            vertical: 8.0,
                          ),
                          child: Icon(
                            Icons.remove,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Text(
                          '${item.quantity}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: item.inStock
                            ? () => controller.updateServerCartItemQuantity(
                                item.id,
                                item.quantity.value + 1,
                              )
                            : null,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 5.0,
                            vertical: 8.0,
                          ),
                          child: Icon(Icons.add, size: 18, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildApplyCoupon() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFCFCFC),
          border: Border.all(color: const Color(0xFFDBDBDB)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Image.asset(AssetConst.applyCoupon),
            SizedBox(width: 8),
            Expanded(child: Text('Apply Coupon')),
            Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceSummary(CartController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: Column(
        children: [
          InkWell(
            onTap: () => controller.priceSummaryExpanded.toggle(),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Price Summary',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontSize: 20,
                    ),
                  ),
                ),
                Obx(
                  () => Icon(
                    controller.priceSummaryExpanded.value
                        ? Icons.expand_less
                        : Icons.expand_more,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Obx(() {
            final itemsTotal = controller.itemsTotal.value;
            final grandTotal = controller.grandTotal.value;
            return Column(
              children: [
                if (controller.priceSummaryExpanded.value) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CustomText(
                        text: 'Items Total',
                        color: AppColors.black,
                      ),
                      CustomText(text: '₹${itemsTotal.toStringAsFixed(2)}'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildDashedDivider(),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CustomText(
                        text: 'Total MRP (incl. of taxes)',
                        color: Color(0xff5E5E5E),
                      ),
                      CustomText(
                        text:
                            '₹${controller.totalMrp.value.toStringAsFixed(2)}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          CustomText(
                            text: 'All Discount',
                            color: Color(0xff5E5E5E),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.expand_more,
                            size: 16,
                            color: Color(0xff5E5E5E),
                          ),
                        ],
                      ),
                      CustomText(
                        text:
                            '-₹${controller.totalDiscount.value.toStringAsFixed(2)}',
                        color: Color(0xff00B24D),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CustomText(
                        text: 'Include all taxes',
                        color: Color(0xff5E5E5E),
                      ),
                      CustomText(
                        text: '+₹${controller.taxes.value.toStringAsFixed(2)}',
                        color: Color(0xffFF0C0C),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CustomText(
                        text: 'Delivery Charges',
                        color: Color(0xff5E5E5E),
                      ),
                      controller.deliveryCharges.value == 0
                          ? const CustomText(
                              text: 'Free',
                              color: Color(0xff00B24D),
                            )
                          : CustomText(
                              text:
                                  '₹${controller.deliveryCharges.value.toStringAsFixed(2)}',
                              color: Color(0xff5E5E5E),
                            ),
                    ],
                  ),
                ],
                Divider(color: AppColors.borderEE),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomText(
                      text: 'Grand Total',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                    CustomText(
                      text: '₹${grandTotal.toStringAsFixed(2)}',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCoinsBanner(CartController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFFF4E9FD)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2.0),
              child: AavakCoin(size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Obx(() {
                final coins = controller.earningCoins.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "You're Earning $coins coins",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xff59178B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your $coins aavak coins unlock exciting discount and future beauty treats!',
                      style: const TextStyle(
                        color: Color(0xff9427E8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashedDivider({
    double dashWidth = 6,
    double dashSpace = 4,
    Color color = const Color(0xFFE3E3E7),
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.constrainWidth() / (dashWidth + dashSpace))
            .floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => SizedBox(
              width: dashWidth,
              height: 1,
              child: DecoratedBox(decoration: BoxDecoration(color: color)),
            ),
          ),
        );
      },
    );
  }
}
