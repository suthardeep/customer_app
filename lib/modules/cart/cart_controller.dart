import 'package:flutter/material.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/cart_service.dart';
import 'package:aavak_egs/models/cart_item.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';

class CartController extends GetxController {
  final CartService _cart = CartService.instance;

  final RxList<CartItem> items = <CartItem>[].obs;
  final RxDouble itemsTotal = 0.0.obs;
  final RxDouble totalMrp = 0.0.obs;
  final RxDouble totalDiscount = 0.0.obs;
  final RxDouble taxes = 0.0.obs;
  final RxDouble deliveryCharges = 0.0.obs;
  final RxDouble grandTotal = 0.0.obs;
  final RxInt earningCoins = 0.obs;
  final RxBool priceSummaryExpanded = true.obs;

  @override
  void onInit() {
    super.onInit();
    _recompute();
    ever<int>(_cart.badgeCount, (_) => _recompute());
  }

  void _recompute() {
    items.assignAll(_cart.items);
    final double itemsTotalVal = _cart.totalAmount;
    final double totalMrpVal = _cart.items.fold<double>(
      0.0,
      (s, e) => s + (e.mrp * e.quantity.value),
    );
    final double totalDiscountVal = (totalMrpVal - itemsTotalVal).clamp(
      0.0,
      double.infinity,
    );
    final double taxesVal = double.parse((itemsTotalVal * 0.05).toStringAsFixed(2));
    const double deliveryChargesVal = 0.0;
    final double grandTotalVal = itemsTotalVal + taxesVal + deliveryChargesVal;

    itemsTotal.value = itemsTotalVal;
    totalMrp.value = totalMrpVal;
    totalDiscount.value = totalDiscountVal;
    taxes.value = taxesVal;
    deliveryCharges.value = deliveryChargesVal;
    grandTotal.value = grandTotalVal;

    // Simple coin rule: 30 coins per item (matches screenshot example)
    earningCoins.value = items.length * 30;
  }

  void adjustQuantity(String productId, int delta, {CartItem? item}) {
    _cart.adjustQuantity(productId, delta);
    _recompute();
  }

  void removeItem(String productId) {
    _cart.removeProduct(productId);
    _recompute();
  }

  void openProductDetail(String productId) {
    Get.toNamed(RouterUtils.productDetail, arguments: {'productId': productId});
  }

  /// Navigate to payment selection screen
  Future<void> proceedToPayment() async {
    if (items.isEmpty) {
      SnackBarUtils.showSimple(
        title: 'Empty Cart',
        message: 'Please add items to cart before proceeding to payment',
        color: Colors.orange,
      );
      return;
    }

    // Navigate to payment screen with cart details
    final result = await Get.toNamed(
      RouterUtils.paymentSelection,
      arguments: {
        'totalAmount': grandTotal.value.round(),
        'aavakCoinsBalance': 1502, // TODO: Fetch from WalletController
        'orderDetails': {
          'itemCount': items.length,
          'itemsTotal': itemsTotal.value,
          'totalMrp': totalMrp.value,
          'totalDiscount': totalDiscount.value,
          'taxes': taxes.value,
          'deliveryCharges': deliveryCharges.value,
          'grandTotal': grandTotal.value,
          'earningCoins': earningCoins.value,
        },
      },
    );
    // final result = {'success': true, 'method': 'Razorpay'};
    // Handle payment result
    if (result != null && result['success'] == true) {
      SnackBarUtils.showSimple(
        title: 'Success',
        message: 'Order placed successfully via ${result['method']}!',
        color: Colors.green,
      );
      // TODO: Clear cart and navigate to order confirmation
    }
  }
}
