import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/custom/aavak_coin.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/orders/orders_controller.dart';
import 'package:intl/intl.dart';
import 'package:aavak_egs/modules/orders/order_tracking_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OrdersController());

    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      appBar: const SimpleAppBar(
        title: 'Order History',
        showBack: true,
        showBottomDivider: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final orders = controller.orders;
        if (orders.isEmpty) {
          return const Center(child: Text('No orders found'));
        }

        return ListView.separated(
          padding: EdgeInsets.all(0),
          itemCount: orders.length,
          separatorBuilder: (_, _) => Divider(color: AppColors.borderEE, thickness: 1),
          itemBuilder: (context, index) {
            final order = orders[index];
            return _buildOrderCard(order);
          },
        );
      }),
    );
  }

  Widget _buildOrderCard(OrderItem order) {
    return InkWell(
      onTap: () => Get.to(() => OrderTrackingScreen(order: order)),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.lightSurface,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: 10),
                // Product Image - Full Height
                Container(
                  width: 70,
                  margin: EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: AppColors.lightSurface,
                    border: Border.all(color: AppColors.borderEE, width: 1),
                    borderRadius: const BorderRadius.all(Radius.circular(8)),
                  ),
                  clipBehavior: Clip.hardEdge,
                  padding: EdgeInsets.all(10),
                  child: CachedNetworkImage(
                    imageUrl: order.image,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppColors.lightBackground,
                      child: Center(
                        child: Icon(
                          Icons.image,
                          color: AppColors.lightTextSecondary,
                          size: 24,
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.lightSurface,
                      child: Center(
                        child: Icon(
                          Icons.image_not_supported,
                          color: AppColors.lightTextSecondary,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Product Name and Date
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            order.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightText,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Delivered on ${DateFormat('d MMM yyyy').format(order.deliveredDate)}',
                            style: TextStyle(fontSize: 12, color: AppColors.grayAA),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Rating and Coins Section
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          // Coins Earned Text
                          if (!order.showFullMessage)
                            Text.rich(
                              TextSpan(
                                children: [
                                  const TextSpan(
                                    text: 'Earned ',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Color(0xff003D54),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  TextSpan(
                                    text: '${order.coinsEarned}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Color(0xff003D54),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 2),
                                      child: AavakCoin(size: 12),
                                    ),
                                  ),
                                  const TextSpan(
                                    text: 'Coins',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Color(0xff003D54),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 20),
              ],
            ),
            if (order.showFullMessage) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ...List.generate(
                    5,
                    (index) => Padding(
                      padding: const EdgeInsets.only(right: 3),
                      child: Icon(Icons.star_outline, size: 24, color: AppColors.accent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.lightSurface,
                      AppColors.cyanLight,
                      AppColors.lightSurface,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: '🎉 '),
                      const TextSpan(
                        text: 'You earn ',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xff003D54),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: AavakCoin(size: 12),
                        ),
                      ),
                      TextSpan(
                        text: '${order.coinsEarned}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xff003D54),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(
                        text: ' Coins in this purchase. ',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xff003D54),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const TextSpan(text: '🎉'),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
