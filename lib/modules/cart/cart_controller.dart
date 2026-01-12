import 'package:flutter/material.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/cart_service.dart';
import 'package:aavak_egs/services/api/cart_api_service.dart';
import 'package:aavak_egs/modules/home/home_controller.dart';
import 'package:aavak_egs/models/cart_item.dart';
import 'package:aavak_egs/models/order_model.dart';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:aavak_egs/utils/loading_dialog.dart';

class CartController extends GetxController {
  final CartService _cart = CartService.instance;

  final RxList<CartItemModel> items = <CartItemModel>[].obs;
  final RxDouble itemsTotal = 0.0.obs;
  final RxDouble totalMrp = 0.0.obs;
  final RxDouble totalDiscount = 0.0.obs;
  final RxDouble taxes = 0.0.obs;
  final RxDouble deliveryCharges = 0.0.obs;
  final RxDouble grandTotal = 0.0.obs;
  final RxInt earningCoins = 0.obs;
  final RxBool priceSummaryExpanded = true.obs;
  final RxBool isLoading = false.obs;

  // Server cart data
  CartModel? serverCart;
  final RxList<CartItemModel> serverItems = <CartItemModel>[].obs;

  // Buy-now mode
  final RxBool isBuyNowMode = false.obs;
  CheckoutSessionModel? buyNowCheckoutSession;
  final RxList<CartItemModel> buyNowItems = <CartItemModel>[].obs;

  @override
  void onInit() {
    super.onInit();

    // Check if this is a buy-now flow
    final args = Get.arguments;
    if (args is Map<String, dynamic> && args['buyNow'] == true) {
      isBuyNowMode.value = true;
      buyNowCheckoutSession = args['checkoutSession'] as CheckoutSessionModel?;
      if (args['cartItems'] is List<CartItemModel>) {
        buyNowItems.value = args['cartItems'] as List<CartItemModel>;
      } else if (args['cartItems'] is List) {
        buyNowItems.value = (args['cartItems'] as List)
            .map((item) => item as CartItemModel)
            .toList();
      }
      _recomputeFromBuyNow();
    } else {
      loadCartFromServer();
    }

    ever<int>(_cart.badgeCount, (_) {
      if (!isBuyNowMode.value) {
        _recompute();
      }
    });
  }

  /// Load cart from server API
  Future<void> loadCartFromServer() async {
    try {
      isLoading.value = true;

      final response = await CartApiService.instance.getCart();

      if (response.status == ApiStatus.success) {
        serverCart = response.data;
        serverItems.value = serverCart!.items;

        // Use server cart data for totals
        itemsTotal.value = serverCart!.totalAmount;
        grandTotal.value = serverCart!.totalAmount;

        // Calculate other values from server data
        totalMrp.value = serverItems.fold<double>(0.0, (sum, item) {
          // Assuming MRP is higher than price
          return sum + (item.subtotal * 1.2); // Estimate MRP as 20% higher
        });
        totalDiscount.value = (totalMrp.value - itemsTotal.value).clamp(
          0.0,
          double.infinity,
        );
        taxes.value = 0.0; // Server cart doesn't include tax breakdown yet
        deliveryCharges.value =
            0.0; // Server cart doesn't include delivery charges yet

        // Calculate earning coins from server data
        earningCoins.value = serverItems.fold<int>(
          0,
          (sum, item) => sum + item.earnCoins,
        );

        // Sync local cart with server cart for consistency
        _syncLocalCartWithServer();
      } else {
        // Fallback to local cart if API fails
        _recomputeFromLocal();
      }
    } catch (e) {
      print('Error loading cart from server: $e');
      // Fallback to local cart
      _recomputeFromLocal();
    } finally {
      isLoading.value = false;
    }
  }

  /// Recompute from buy-now checkout session
  void _recomputeFromBuyNow() {
    if (buyNowCheckoutSession == null) return;

    serverItems.value = buyNowItems;
    items.assignAll(buyNowItems);

    // Use checkout session totals
    itemsTotal.value = buyNowCheckoutSession!.subtotal;
    grandTotal.value = buyNowCheckoutSession!.amountToPay;

    // Calculate MRP from items
    totalMrp.value = buyNowCheckoutSession!.items.fold<double>(
      0.0,
      (sum, item) => sum + (double.tryParse(item.mrp) ?? 0.0) * item.quantity,
    );

    totalDiscount.value = (totalMrp.value - itemsTotal.value).clamp(
      0.0,
      double.infinity,
    );
    taxes.value = buyNowCheckoutSession!.gstAmountValue;
    deliveryCharges.value = buyNowCheckoutSession!.shippingChargesValue;

    // Calculate earning coins from checkout session items
    earningCoins.value = buyNowCheckoutSession!.items.fold<int>(
      0,
      (sum, item) => sum + item.earnCoins,
    );
  }

  /// Recompute from local cart (fallback)
  void _recompute() {
    if (isBuyNowMode.value) {
      _recomputeFromBuyNow();
      return;
    }
    _recomputeFromLocal();
  }

  void _recomputeFromLocal() {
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
    final double taxesVal = double.parse(
      (itemsTotalVal * 0.05).toStringAsFixed(2),
    );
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

  /// Sync local cart with server cart data
  void _syncLocalCartWithServer() {
    // Directly use server items (already CartItemModel)
    _cart.items.clear();
    _cart.items.addAll(serverItems);

    // Recalculate badge count
    _cart.badgeCount.value = serverItems.fold<int>(
      0,
      (sum, item) => sum + item.quantity.value,
    );

    print(
      'Server cart synced: ${serverItems.length} items, badge: ${_cart.badgeCount.value}',
    );
  }

  void adjustQuantity(String productId, int delta, {CartItemModel? item}) {
    _cart.adjustQuantity(productId, delta);
    // Reload cart from server after adjustment
    loadCartFromServer();
  }

  void removeItem(String productId) {
    _cart.removeProduct(productId);
    // Reload cart from server after removal
    loadCartFromServer();
  }

  /// Remove item by cart item ID (for server cart items)
  Future<void> removeServerCartItem(String cartItemId) async {
    LoadingDialog.show(message: 'Removing from cart...');

    try {
      final response = await CartApiService.instance.removeFromCart(
        cartItemId: cartItemId,
      );

      LoadingDialog.hide();

      if (response.status == ApiStatus.success) {
        SnackBarUtils.showSimple(
          title: 'Removed',
          message: 'Item removed from cart',
        );
        // Reload cart
        await loadCartFromServer();
      } else {
        SnackBarUtils.showSimple(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to remove item',
        );
      }
    } catch (e) {
      LoadingDialog.hide();
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Failed to remove item: $e',
      );
    }
  }

  /// Update cart item quantity (for server cart items)
  Future<void> updateServerCartItemQuantity(
    String cartItemId,
    int newQuantity,
  ) async {
    if (newQuantity <= 0) {
      await removeServerCartItem(cartItemId);
      return;
    }

    LoadingDialog.show(message: 'Updating quantity...');

    try {
      final response = await CartApiService.instance.updateCartItem(
        cartItemId: cartItemId,
        quantity: newQuantity,
      );

      LoadingDialog.hide();

      if (response.status == ApiStatus.success) {
        // Reload cart
        await loadCartFromServer();
      } else {
        SnackBarUtils.showSimple(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to update quantity',
        );
      }
    } catch (e) {
      LoadingDialog.hide();
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Failed to update quantity: $e',
      );
    }
  }

  void openProductDetail(String productId) {
    Get.toNamed(RouterUtils.productDetail, arguments: {'productId': productId});
  }

  /// Navigate to payment selection screen
  Future<void> proceedToPayment() async {
    // In buy-now mode, use buy-now items
    if (isBuyNowMode.value) {
      if (buyNowItems.isEmpty) {
        SnackBarUtils.showSimple(
          title: 'Empty Cart',
          message: 'Please add items to cart before proceeding to checkout',
          color: Colors.orange,
        );
        return;
      }

      // Navigate to payment with buy-now checkout session
      Get.toNamed(
        RouterUtils.paymentSelection,
        arguments: {
          'totalAmount': grandTotal.value,
          'checkoutSession': buyNowCheckoutSession,
          'orderDetails': {
            'addressId': buyNowCheckoutSession?.addressId ?? '',
            'cartItems': buyNowItems,
            'isBuyNow': true,
          },
        },
      );
      return;
    }

    // Regular cart flow
    if (serverItems.isEmpty && items.isEmpty) {
      SnackBarUtils.showSimple(
        title: 'Empty Cart',
        message: 'Please add items to cart before proceeding to checkout',
        color: Colors.orange,
      );
      return;
    }

    await _proceedToCheckout();
  }

  /// Proceed to checkout with address and payment method selection
  Future<void> _proceedToCheckout() async {
    // Get selected address from HomeController
    final homeController = Get.find<HomeController>();
    final selectedAddress = homeController.selectedAddress;

    if (selectedAddress == null) {
      SnackBarUtils.showSimple(
        title: 'No Address Selected',
        message:
            'Please select a delivery address before proceeding to checkout',
        color: Colors.orange,
      );
      // Open location bottom sheet to select address
      homeController.openLocationBottomSheet();
      return;
    }

    // Navigate to payment selection screen with cart total
    // The payment screen will handle creating checkout session with selected payment method
    Get.toNamed(
      RouterUtils.paymentSelection,
      arguments: {
        'totalAmount': grandTotal.value,
        'orderDetails': {
          'addressId': selectedAddress.id,
          'cartItems': serverItems.isNotEmpty ? serverItems : items,
        },
      },
    );
  }
}
