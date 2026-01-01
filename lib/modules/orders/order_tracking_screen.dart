import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:aavak_egs/modules/orders/orders_controller.dart';
import 'package:aavak_egs/modules/orders/order_progress_tracker.dart';
import 'package:aavak_egs/modules/orders/order_updates_sheet.dart';

class OrderTrackingScreen extends StatelessWidget {
  final OrderItem order;
  const OrderTrackingScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final progressStep = order.status.index + 1; // 1..4

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const SimpleAppBar(title: 'Order Tracking', showBack: true),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderHeader(),
            const SizedBox(height: 16),
            Container(
              color: AppColors.white,
              child: Column(
                children: [
                  _buildProductSummary().paddingSymmetric(horizontal: 16),
                  const SizedBox(height: 18),
                  const Divider(height: 1, thickness: 1, color: AppColors.borderEE),
                  const SizedBox(height: 18),
                  OrderProgressTracker(progressStep: progressStep),
                  const SizedBox(height: 18),
                  _buildArrivingAndTrack(
                    context,
                    progressStep,
                  ).paddingSymmetric(horizontal: 16),
                  const SizedBox(height: 18),
                  const Divider(height: 1, thickness: 1, color: AppColors.borderEE),
                  const SizedBox(height: 18),
                  _buildActionButtons().paddingSymmetric(horizontal: 16),
                  const SizedBox(height: 18),
                  _buildShippingAddress().paddingSymmetric(horizontal: 16),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1, thickness: 1, color: AppColors.borderEE),
          _buildSupportDownloadRow().paddingSymmetric(horizontal: 16, vertical: 12),
          const SizedBox(height: 18),
        ],
      ),
    );
  }

  Widget _buildOrderHeader() {
    return Container(
      color: AppColors.lightBackground,
      padding: const EdgeInsets.all(16),
      child: Row(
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
                      await Clipboard.setData(ClipboardData(text: order.id));
                      Get.snackbar(
                        'Copied',
                        'Order ID copied',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    },
                    child: Icon(Icons.copy, size: 16, color: AppColors.grayAA),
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
            errorWidget: (c, u, e) => Container(color: AppColors.lightBackground),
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
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.black),
            ),
          ],
        ).paddingOnly(top: 4),
      ],
    );
  }

  Widget _buildArrivingAndTrack(BuildContext context, int progressStep) {
    final baseDate = order.deliveredDate;

    String fmtDate(DateTime dt) => DateFormat('EEE, d MMM yyyy').format(dt).toLowerCase();
    String fmtDateTime(DateTime dt) =>
        DateFormat('EEE, d MMM yyyy - h:mma').format(dt).toLowerCase();
    DateTime at(int dayOffset, int hour, int minute) =>
        DateTime(baseDate.year, baseDate.month, baseDate.day + dayOffset, hour, minute);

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
        : (progressStep > filteredUpdates.length ? filteredUpdates.length : progressStep);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Arriving On',
              style: TextStyle(fontSize: 12, color: AppColors.grayAA),
            ),
            const SizedBox(height: 6),
            Text(
              DateFormat('d MMM yyyy').format(order.deliveredDate),
              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.black),
            ),
            const SizedBox(height: 6),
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
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: const [
                  Text('See all updates', style: TextStyle(color: AppColors.seeAllBlue)),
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
                      await Clipboard.setData(ClipboardData(text: order.trackingId));
                      SnackBarUtils.showSimple(
                        title: 'Copied',
                        message: 'Tracking ID copied',
                      );
                    }
                  },
                  child: Icon(Icons.copy, size: 16, color: AppColors.grayAA),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.lightSurface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: AppColors.lightText,
                ),
                onPressed: () {},
                child: const Text('Cancel Order'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.lightSurface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: AppColors.lightText,
                ),
                onPressed: () {},
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.share_outlined, size: 20),
                    SizedBox(width: 10),
                    Text('Share'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildShippingAddress() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Shipping Address',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.black),
        ),
        const SizedBox(height: 8),
        Text(
          order.shippingName.isNotEmpty ? order.shippingName : 'Name',
          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.black),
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

  Widget _buildSupportDownloadRow() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.brandPrimary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
}
