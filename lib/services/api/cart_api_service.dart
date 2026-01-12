import 'package:aavak_egs/api/api.dart';
import 'package:aavak_egs/api/api_const.dart';
import 'package:aavak_egs/api/api_res.dart';
import 'package:aavak_egs/models/cart_item.dart';

/// Service for cart-related API calls
class CartApiService {
  CartApiService._();
  static final CartApiService instance = CartApiService._();

  /// Get the current cart for the logged-in customer
  ///
  /// Example:
  /// ```dart
  /// final response = await CartApiService.instance.getCart();
  /// if (response.status == ApiStatus.success) {
  ///   final cart = response.data;
  ///   print('Total items: ${cart.totalItems}');
  ///   print('Total amount: ${cart.totalAmount}');
  /// }
  /// ```
  Future<ApiRes<CartModel>> getCart() async {
    try {
      final response = await Api.client.get<CartModel>(
        endPoint: ApiConst.cart,
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Add an item to the cart
  ///
  /// Parameters:
  /// - [variantId]: The product variant ID to add
  /// - [quantity]: Quantity to add (default: 1)
  ///
  /// Example:
  /// ```dart
  /// final response = await CartApiService.instance.addToCart(
  ///   variantId: 'd6986672-31fb-4171-8119-ae4735e22dfa',
  ///   quantity: 2,
  /// );
  /// if (response.status == ApiStatus.success) {
  ///   // Item added successfully
  /// }
  /// ```
  Future<ApiRes<CartItemModel>> addToCart({
    required String variantId,
    int quantity = 1,
  }) async {
    try {
      final requestBody = {
        'variantId': variantId,
        'quantity': quantity,
      };

      final response = await Api.client.post<CartItemModel>(
        endPoint: ApiConst.cartItems,
        requestBody: requestBody,
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Update the quantity of a cart item
  ///
  /// Parameters:
  /// - [cartItemId]: The cart item ID to update
  /// - [quantity]: New quantity
  ///
  /// Example:
  /// ```dart
  /// final response = await CartApiService.instance.updateCartItem(
  ///   cartItemId: '2a98accd-8f87-4d00-9ed0-c373d85492d5',
  ///   quantity: 3,
  /// );
  /// ```
  Future<ApiRes<CartItemModel>> updateCartItem({
    required String cartItemId,
    required int quantity,
  }) async {
    try {
      final requestBody = {
        'quantity': quantity,
      };

      final response = await Api.client.patch<CartItemModel>(
        endPoint: '${ApiConst.cartItems}/$cartItemId',
        requestBody: requestBody,
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Remove an item from the cart
  ///
  /// Example:
  /// ```dart
  /// final response = await CartApiService.instance.removeFromCart(
  ///   cartItemId: '2a98accd-8f87-4d00-9ed0-c373d85492d5',
  /// );
  /// if (response.status == ApiStatus.success) {
  ///   // Item removed successfully
  /// }
  /// ```
  Future<ApiRes<dynamic>> removeFromCart({required String cartItemId}) async {
    try {
      final response = await Api.client.delete<dynamic>(
        endPoint: '${ApiConst.cartItems}/$cartItemId',
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Clear the entire cart
  ///
  /// Example:
  /// ```dart
  /// final response = await CartApiService.instance.clearCart();
  /// if (response.status == ApiStatus.success) {
  ///   // Cart cleared successfully
  /// }
  /// ```
  Future<ApiRes<dynamic>> clearCart() async {
    try {
      final response = await Api.client.delete<dynamic>(
        endPoint: ApiConst.cart,
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get cart item count (convenience method)
  ///
  /// Returns the total number of items in the cart
  ///
  /// Example:
  /// ```dart
  /// final response = await CartApiService.instance.getCartItemCount();
  /// if (response.status == ApiStatus.success) {
  ///   final cart = response.data;
  ///   print('Cart has ${cart.totalItems} items');
  /// }
  /// ```
  Future<ApiRes<CartModel>> getCartItemCount() async {
    return await getCart();
  }
}
