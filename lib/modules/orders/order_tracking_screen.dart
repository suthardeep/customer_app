import 'package:aavak_egs/custom/aavak_coin.dart';
import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/custom/custom_text.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:aavak_egs/modules/orders/orders_controller.dart';
import 'package:aavak_egs/modules/orders/order_progress_tracker.dart';
import 'package:aavak_egs/modules/orders/return_progress_tracker.dart';
import 'package:aavak_egs/modules/orders/order_updates_sheet.dart';
import 'package:aavak_egs/utils/router_utils.dart';

class OrderTrackingScreen extends StatelessWidget {
  final OrderItem order;
  const OrderTrackingScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final isReturning = order.isReturning;
    final progressStep = isReturning
        ? (order.returnStatus.index) // 1..3 for return
        : (order.status.index + 1); // 1..4 for order

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: SimpleAppBar(
        title: isReturning ? 'Return Order' : 'Order Tracking',
        showBack: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderHeader(isReturning),
            const SizedBox(height: 16),
            Container(
              color: AppColors.white,
              child: Column(
                children: [
                  _buildProductSummary().paddingSymmetric(horizontal: 16),
                  const SizedBox(height: 18),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.borderEE,
                  ),
                  const SizedBox(height: 18),
                  isReturning
                      ? ReturnProgressTracker(progressStep: progressStep)
                      : OrderProgressTracker(progressStep: progressStep),
                  const SizedBox(height: 18),
                  if (isReturning)
                    _buildReturnPaymentMessage().paddingSymmetric(
                      horizontal: 16,
                    )
                  else
                    _buildArrivingAndTrack(
                      context,
                      progressStep,
                    ).paddingSymmetric(horizontal: 16),
                  if (!isReturning)
                    _ratingWidget().paddingSymmetric(horizontal: 16),
                  const SizedBox(height: 18),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.borderEE,
                  ),
                  const SizedBox(height: 18),
                  if (!isReturning)
                    _buildActionButtons().paddingSymmetric(horizontal: 16),
                  if (!isReturning) const SizedBox(height: 18),
                  _buildShippingAddress(
                    isReturning,
                  ).paddingSymmetric(horizontal: 16),
                  const SizedBox(height: 24),
                  if (!isReturning)
                    _completedActionButtons().paddingSymmetric(horizontal: 16),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: order.status == OrderStatus.delivered && !isReturning
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.borderEE,
                ),
                _buildSupportDownloadRow().paddingSymmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                const SizedBox(height: 18),
              ],
            ),
    );
  }

  Widget _buildOrderHeader(bool isReturning) {
    return Container(
      color: AppColors.lightBackground,
      padding: const EdgeInsets.all(16),
      child: isReturning
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Return',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.grayAA,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Order ID : ${order.id}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () async {
                        await Clipboard.setData(ClipboardData(text: order.id));
                        Get.snackbar(
                          'Copied',
                          'Order ID copied',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                      child: Icon(
                        Icons.copy,
                        size: 16,
                        color: AppColors.grayAA,
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order ID',
                      style: TextStyle(fontSize: 12, color: AppColors.grayAA),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          order.id,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.black,
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () async {
                            await Clipboard.setData(
                              ClipboardData(text: order.id),
                            );
                            Get.snackbar(
                              'Copied',
                              'Order ID copied',
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          },
                          child: Icon(
                            Icons.copy,
                            size: 16,
                            color: AppColors.grayAA,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Order Date',
                      style: TextStyle(fontSize: 12, color: AppColors.grayAA),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormat('d MMM yyyy').format(order.deliveredDate),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildProductSummary() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 65,
          height: 65,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderEE),
          ),
          clipBehavior: Clip.hardEdge,
          child: CachedNetworkImage(
            imageUrl: order.image,
            fit: BoxFit.cover,
            placeholder: (c, u) => Container(color: AppColors.lightBackground),
            errorWidget: (c, u, e) =>
                Container(color: AppColors.lightBackground),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    'Quantity : ${order.quantity}',
                    style: const TextStyle(color: AppColors.grayAA),
                  ),
                ],
              ),
            ],
          ).paddingOnly(top: 4),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '₹${order.price.toStringAsFixed(0)}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
            ),
          ],
        ).paddingOnly(top: 4),
      ],
    );
  }

  Widget _buildArrivingAndTrack(BuildContext context, int progressStep) {
    final baseDate = order.deliveredDate;

    String fmtDate(DateTime dt) =>
        DateFormat('EEE, d MMM yyyy').format(dt).toLowerCase();
    String fmtDateTime(DateTime dt) =>
        DateFormat('EEE, d MMM yyyy - h:mma').format(dt).toLowerCase();
    DateTime at(int dayOffset, int hour, int minute) => DateTime(
      baseDate.year,
      baseDate.month,
      baseDate.day + dayOffset,
      hour,
      minute,
    );

    final baseUpdates = <Map<String, dynamic>>[
      {
        'title': 'Order Packed',
        'subtitle': '4th June 2024, 09:27 AM',
        'details': [
          'Your Order has been placed.',
          fmtDateTime(at(-2, 9, 27)),
          'Seller has processed your order.',
          fmtDateTime(at(-2, 11, 3)),
          'Your item has been picked up by courier partner.',
          fmtDateTime(at(-2, 11, 3)),
        ],
        'date': fmtDate(at(-2, 0, 0)),
      },
      {
        'title': 'Shipped',
        'subtitle': 'Your item has been shipped.',
        'details': [
          'Xpressbees - ${order.trackingId.isNotEmpty ? order.trackingId : '—'}',
          'Your item has been shipped.',
          fmtDateTime(at(-1, 11, 51)),
          'Your item has arrived at a Facility',
          fmtDateTime(at(-1, 14, 38)),
          'Your item has leave at a Facility',
          fmtDateTime(at(-1, 16, 18)),
        ],
        'date': fmtDate(at(-1, 0, 0)),
      },
      {
        'title': 'Out For Delivery',
        'subtitle': 'Item yet to be delivered.',
        'details': const <String>[],
        'date': fmtDate(at(0, 0, 0)),
      },
      {
        'title': 'Delivered',
        'subtitle': 'Item delivered.',
        'details': const <String>[],
        'date': '${fmtDate(at(0, 0, 0))} - 4:18pm - ahmedabad',
      },
    ];

    final filteredUpdates = List<Map<String, dynamic>>.from(baseUpdates);

    // Ensure only one of "Out For Delivery" or "Delivered" is shown at a time.
    if (order.status == OrderStatus.delivered) {
      filteredUpdates.removeWhere(
        (u) => (u['title'] as String?)?.toLowerCase() == 'out for delivery',
      );
    } else {
      filteredUpdates.removeWhere(
        (u) => (u['title'] as String?)?.toLowerCase() == 'delivered',
      );
    }

    final adjustedProgress = filteredUpdates.isEmpty
        ? 0
        : (progressStep > filteredUpdates.length
              ? filteredUpdates.length
              : progressStep);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.status == OrderStatus.delivered
                      ? 'Delivered On'
                      : 'Arriving On',
                  style: TextStyle(fontSize: 12, color: AppColors.grayAA),
                ),
                const SizedBox(height: 6),
                Text(
                  DateFormat('d MMM yyyy').format(order.deliveredDate),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Xpressbee Track ID',
                  style: TextStyle(fontSize: 12, color: AppColors.grayAA),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      order.trackingId.isNotEmpty ? order.trackingId : '—',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () async {
                        if (order.trackingId.isNotEmpty) {
                          await Clipboard.setData(
                            ClipboardData(text: order.trackingId),
                          );
                          SnackBarUtils.showSimple(
                            title: 'Copied',
                            message: 'Tracking ID copied',
                          );
                        }
                      },
                      child: Icon(
                        Icons.copy,
                        size: 16,
                        color: AppColors.grayAA,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        if (order.status == OrderStatus.delivered) ...[
          const SizedBox(height: 6),
          Text(
            'Exchange/ Return available till 12 November 2025',
            style: TextStyle(fontSize: 12, color: AppColors.grayAA),
          ),
        ],
        TextButton(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              builder: (c) => FractionallySizedBox(
                heightFactor: 0.68,
                child: OrderUpdatesSheet(
                  progressStep: adjustedProgress,
                  updates: filteredUpdates,
                ),
              ),
            );
          },
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: const [
              Text(
                'See all updates',
                style: TextStyle(color: AppColors.seeAllBlue),
              ),
              SizedBox(width: 6),
              RotatedBox(
                quarterTurns: 2,
                child: Icon(
                  Icons.arrow_back_ios_new,
                  size: 12,
                  color: AppColors.seeAllBlue,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ratingWidget() {
    if (order.status != OrderStatus.delivered) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            CustomText(
              text: 'Rate This Product ',
              fontWeight: FontWeight.w500,
              color: AppColors.grayAA,
            ),
            ...List.generate(
              5,
              (index) => Padding(
                padding: const EdgeInsets.only(right: 3),
                child: Icon(
                  Icons.star_outline,
                  size: 24,
                  color: AppColors.accent,
                ),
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
        SizedBox(height: 6),
      ],
    );
  }

  Widget _completedActionButtons() {
    final isNotDelivered = order.status != OrderStatus.delivered;
    if (isNotDelivered) {
      return SizedBox.shrink();
    }
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: CustomRaisedButton(
                  onTap: () {
                    Get.toNamed(RouterUtils.returnOrder, arguments: order);
                  },
                  text: 'Return Order',
                  isFilled: false,
                  textColor: AppColors.black,
                  bgBorderColor: AppColors.black,
                  padding: 10,
                  border: 10,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: CustomRaisedButton(
                  onTap: () {},
                  text: 'Buy Again',
                  isFilled: false,
                  textColor: AppColors.black,
                  bgBorderColor: AppColors.black,
                  padding: 10,
                  border: 10,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Divider(height: 1, thickness: 1, color: AppColors.borderEE),
        const SizedBox(height: 18),
        _buildPriceAndPayment().paddingSymmetric(horizontal: 16),
        const SizedBox(height: 18),
        _buildNeedHelp().paddingSymmetric(horizontal: 16),
        SizedBox(height: 48),
      ],
    );
  }

  Widget _buildActionButtons() {
    final isDelivered = order.status == OrderStatus.delivered;

    if (isDelivered) {
      return SizedBox.shrink();
    } else {
      // Side by side buttons for incomplete orders
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: CustomRaisedButton(
                    onTap: () {},
                    text: 'Cancel Order',
                    isFilled: false,
                    textColor: AppColors.black,
                    bgBorderColor: AppColors.black,
                    padding: 10,
                    border: 10,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: CustomRaisedButton(
                    onTap: () {},
                    isFilled: false,
                    textColor: AppColors.black,
                    bgBorderColor: AppColors.black,
                    padding: 10,
                    border: 10,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.share_outlined,
                          size: 20,
                          color: AppColors.black,
                        ),
                        SizedBox(width: 10),
                        CustomText(
                          text: 'Share',
                          color: AppColors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }
  }

  Widget _buildShippingAddress(bool isReturning) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isReturning ? 'Pickup Address' : 'Shipping Address',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          order.shippingName.isNotEmpty ? order.shippingName : 'Name',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          order.shippingAddress.isNotEmpty
              ? order.shippingAddress
              : 'Address not available',
          style: const TextStyle(color: AppColors.grey51),
        ),
        const SizedBox(height: 6),
        Text(
          'Contact Number: ${order.shippingPhone}',
          style: const TextStyle(color: AppColors.grey51),
        ),
      ],
    );
  }

  Widget _buildReturnPaymentMessage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your payment reflected in your bank account 4-5 working days',
          style: const TextStyle(fontSize: 14, color: AppColors.black),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget _buildSupportDownloadRow() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.brandPrimary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
              minimumSize: const Size.fromHeight(48),
              foregroundColor: AppColors.brandPrimary,
            ),
            child: const Text('Support'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
              minimumSize: const Size.fromHeight(48),
              foregroundColor: AppColors.white,
            ),
            child: const Text('Download Invoice'),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceAndPayment() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Total price ',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.grayAA,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '₹${order.price.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.black,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const Text(
          'Paid by UPI',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.grayAA,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildNeedHelp() {
    return Center(
      child: TextButton(
        onPressed: () {},
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: const Text(
          'Need Help?',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.brandPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
