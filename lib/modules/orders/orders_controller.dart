import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/data/mock_products.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';

enum OrderStatus { packed, shipped, outForDelivery, delivered }

enum ReturnStatus { none, returnForReason, confirmPickup, preferredPayment }

class OrderItem {
  final String id;
  final String name;
  final String image;
  final DateTime deliveredDate;
  final double rating;
  final int coinsEarned;
  final bool showFullMessage;

  // New fields
  final double price;
  final int quantity;
  final String trackingId;
  final String shippingName;
  final String shippingAddress;
  final String shippingPhone;
  final OrderStatus status;
  final ReturnStatus returnStatus;

  OrderItem({
    required this.id,
    required this.name,
    required this.image,
    required this.deliveredDate,
    required this.rating,
    required this.coinsEarned,
    this.showFullMessage = true,
    // new defaults
    this.price = 0.0,
    this.quantity = 1,
    this.trackingId = '',
    this.shippingName = '',
    this.shippingAddress = '',
    this.shippingPhone = '',
    this.status = OrderStatus.packed,
    this.returnStatus = ReturnStatus.none,
  });

  bool get isReturning => returnStatus != ReturnStatus.none;
}

class OrdersController extends GetxController {
  final orders = <OrderItem>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    isLoading.value = true;
    try {
      // TODO: Replace with actual API call
      await Future.delayed(const Duration(milliseconds: 500));

      // Use mock products data
      final List<bool> showFullMessages = [true, false, true, false, true];

      orders.value = List.generate(mockProducts.length, (index) {
        final prod = mockProducts[index];
        final status = OrderStatus.values[index % OrderStatus.values.length];
        // Set the 4th order (index 3) to have a return status for testing
        // This order will be delivered status and show the return UI
        final returnStatus = index == 3 ? ReturnStatus.confirmPickup : ReturnStatus.none;
        return OrderItem(
          id: prod.id,
          name: prod.title,
          image: prod.imageUrl,
          deliveredDate: DateTime.now().add(Duration(days: (index % 5) + 3)),
          rating: 4.0 + (index % 2) * 1.0,
          coinsEarned: (prod.earnPoints) * (index + 1) ~/ 2,
          showFullMessage: showFullMessages[index % showFullMessages.length],
          price: prod.price,
          quantity: 1 + (index % 3),
          trackingId: 'XPS${5756867 + index}',
          shippingName: 'John Deo',
          shippingAddress:
              '25, Green Valley Lane, Near Sunset Park, City Center, Springfield, 62704',
          shippingPhone: '1234567890',
          status: status,
          returnStatus: returnStatus,
        );
      });
    } catch (e) {
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Failed to fetch orders: $e',
        color: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
