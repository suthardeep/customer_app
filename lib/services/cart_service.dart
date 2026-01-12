import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/models/product_model.dart';
import 'package:aavak_egs/models/cart_item.dart';
import 'package:aavak_egs/services/api/cart_api_service.dart';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/utils/loading_dialog.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';

class CartService {
  CartService._();
  static final CartService instance = CartService._();

  final RxList<CartItemModel> _items = <CartItemModel>[].obs;
  final RxInt _badgeCount = 0.obs;
  // Map of productId to the variantId currently in cart for that product
  final Map<String, String> _productVariantMap = <String, String>{};
  // Reverse map: variantId -> productId (for finding products by variant)
  final Map<String, String> _variantProductMap = <String, String>{};

  List<CartItemModel> get items => _items;
  // Reactive items for UI observers
  RxList<CartItemModel> get rxItems => _items;

  RxInt get badgeCount => _badgeCount;

  void addProduct(Product p, {int quantity = 1, String? variantIdOverride}) {
    try {
      final variantId =
          variantIdOverride ??
          (p.variants.isNotEmpty ? p.variants.first.id : p.id);
      // Track mapping so product listing can resolve to the correct variant
      _productVariantMap[p.id] = variantId;
      // Also track reverse mapping: variantId -> productId
      _variantProductMap[variantId] = p.id;

      final existing = _items.firstWhere((e) => e.variantId == variantId);
      existing.quantity.value = existing.quantity.value + quantity;
    } catch (_) {
      final variantId =
          variantIdOverride ??
          (p.variants.isNotEmpty ? p.variants.first.id : p.id);
      // Track mapping so product listing can resolve to the correct variant
      _productVariantMap[p.id] = variantId;
      // Also track reverse mapping: variantId -> productId
      _variantProductMap[variantId] = p.id;
      final item = CartItemModel(
        id: '', // Will be set by server
        variantId: variantId,
        quantity: quantity,
        price: p.price.toString(),
        subtotal: p.price * quantity,
        productName: p.title,
        productImage: p.imageUrl,
        earnCoins: 0, // Will be calculated by server
        inStock: true,
      );
      _items.add(item);
    }
    _recalcBadge();
  }

  /// Adjust quantity of an existing cart item by [delta]. If item not present and
  /// delta > 0, it will create a new CartItemModel based on the given Product.
  void adjustQuantity(String productId, int delta, {Product? productSnapshot}) {
    try {
      final item = _items.firstWhere((e) => e.variantId == productId);
      item.quantity.value = item.quantity.value + delta;
      if (item.quantity.value <= 0) {
        // Remove reverse mapping when item is removed
        _variantProductMap.remove(item.variantId);
        // Remove product mapping if this variant was mapped to a product
        _productVariantMap.removeWhere((key, value) => value == item.variantId);
        _items.removeWhere((i) => i.variantId == productId);
      }
    } catch (_) {
      if (delta > 0 && productSnapshot != null) {
        final variantId = productSnapshot.variants.isNotEmpty
            ? productSnapshot.variants.first.id
            : productSnapshot.id;
        // Track mappings
        _productVariantMap[productSnapshot.id] = variantId;
        _variantProductMap[variantId] = productSnapshot.id;
        final item = CartItemModel(
          id: '', // Will be set by server
          variantId: variantId,
          quantity: delta,
          price: productSnapshot.price.toString(),
          subtotal: productSnapshot.price * delta,
          productName: productSnapshot.title,
          productImage: productSnapshot.imageUrl,
          earnCoins: 0,
          inStock: true,
        );
        _items.add(item);
      }
    }
    _recalcBadge();
  }

  void removeProduct(String productId) {
    final item = _items.firstWhereOrNull((p) => p.variantId == productId);
    if (item != null) {
      // Remove reverse mapping
      _variantProductMap.remove(item.variantId);
      // Remove product mapping if this variant was mapped to a product
      _productVariantMap.removeWhere((key, value) => value == item.variantId);
    }
    _items.removeWhere((p) => p.variantId == productId);
    _recalcBadge();
  }

  void clear() {
    for (var p in _items) {
      p.quantity.value = 0;
    }
    _items.clear();
    _recalcBadge();
  }

  int get totalCount => _items.fold(0, (sum, p) => sum + p.quantity.value);

  double get totalAmount => _items.fold(0.0, (sum, p) => sum + p.total);

  /// Check if a variant is already in the cart by variantId
  /// Returns the cart item if found, null otherwise
  CartItemModel? findCartItemByVariantId(String variantId) {
    try {
      return _items.firstWhere((item) => item.variantId == variantId);
    } catch (_) {
      return null;
    }
  }

  /// Check if a product's any variant is in the cart
  /// For products with variants, checks all variant IDs
  /// For products without variants, checks by product ID
  /// Returns the first cart item found, null if none
  CartItemModel? findCartItemByProduct(Product product) {
    // Strategy 1: If product has populated variants list, check each variant
    if (product.variants.isNotEmpty) {
      for (final variant in product.variants) {
        final cartItem = findCartItemByVariantId(variant.id);
        if (cartItem != null) return cartItem;
      }
    }

    // Strategy 2: Check if we have a mapping for this product (from local adds)
    final mappedVariantId = _productVariantMap[product.id];
    if (mappedVariantId != null) {
      final cartItem = findCartItemByVariantId(mappedVariantId);
      if (cartItem != null) return cartItem;
    }

    // Strategy 3: For products without variants, check if product ID matches any variantId
    // This works for single-variant products where variantId == productId
    if (!product.hasVariants) {
      final cartItem = findCartItemByVariantId(product.id);
      if (cartItem != null) return cartItem;
    }

    // Strategy 4: If product has variants but variants list is empty (from list API),
    // use reverse mapping to find cart items that belong to this product
    if (product.hasVariants && product.variants.isEmpty) {
      // First, try checking by product ID (some products use product ID as variant ID)
      final cartItemByProductId = findCartItemByVariantId(product.id);
      if (cartItemByProductId != null) return cartItemByProductId;

      // Then check all cart items using reverse mapping (variantId -> productId)
      // This works when items were added locally and we have the mapping
      for (final cartItem in _items) {
        final productIdForVariant = _variantProductMap[cartItem.variantId];
        if (productIdForVariant == product.id) {
          return cartItem;
        }
      }

      // Also check product-variant mapping as fallback
      for (final cartItem in _items) {
        if (_productVariantMap[product.id] == cartItem.variantId) {
          return cartItem;
        }
      }
    }

    return null;
  }

  void _recalcBadge() {
    _badgeCount.value = _items.fold<int>(0, (sum, p) => sum + p.quantity.value);
  }

  /// Add product with API sync
  /// This method calls the Cart API and updates local cart on success
  /// Falls back to local-only on network errors (not validation errors)
  /// Shows loading dialog during operation
  Future<bool> addProductWithSync(
    Product p, {
    int quantity = 1,
    bool showLoader = true,
  }) async {
    // Check stock before attempting to add
    if (p.variants.isNotEmpty) {
      // Find first available (in-stock) variant
      final availableVariant = p.variants.firstWhereOrNull(
        (v) => v.quantity > 0,
      );
      if (availableVariant == null) {
        if (showLoader) {
          SnackBarUtils.showSimple(
            title: 'Out of Stock',
            message: 'This product is currently out of stock',
            color: Colors.orange,
          );
        }
        return false;
      }
    }

    if (showLoader) {
      LoadingDialog.show(message: 'Adding to cart...');
    }

    try {
      // Use first AVAILABLE variant if product has variants, otherwise use product ID
      final variantId = p.variants.isNotEmpty
          ? (p.variants.firstWhereOrNull((v) => v.quantity > 0)?.id ??
                p.variants.first.id)
          : p.id;

      final response = await CartApiService.instance.addToCart(
        variantId: variantId,
        quantity: quantity,
      );

      if (showLoader) {
        LoadingDialog.hide();
      }

      if (response.status == ApiStatus.success) {
        // Update local cart on successful API call
        addProduct(p, quantity: quantity, variantIdOverride: variantId);
        return true;
      } else {
        // API failed - do NOT add to cart (validation error from server)
        SnackBarUtils.showSimple(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to add item to cart',
          color: Colors.red,
        );
        return false;
      }
    } catch (e) {
      if (showLoader) {
        LoadingDialog.hide();
      }
      // Network error only - show error, do NOT add to cart
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Unable to add to cart. Please check your connection.',
        color: Colors.red,
      );
      return false;
    }
  }

  /// Adjust quantity with API sync
  /// This method updates cart quantity via API and syncs local cart
  /// Shows loading dialog during operation
  Future<bool> adjustQuantityWithSync(
    String productId,
    int delta, {
    Product? productSnapshot,
    String? cartItemId,
    bool showLoader = true,
  }) async {
    if (showLoader) {
      LoadingDialog.show(
        message: delta > 0 ? 'Updating cart...' : 'Removing from cart...',
      );
    }

    try {
      // Find existing cart item
      CartItemModel? existingItem;
      try {
        existingItem = _items.firstWhere((e) => e.variantId == productId);
      } catch (_) {}

      // Calculate new quantity
      final currentQty = existingItem?.quantity.value ?? 0;
      final newQty = currentQty + delta;

      if (newQty <= 0) {
        // Remove from cart
        if (cartItemId != null) {
          final response = await CartApiService.instance.removeFromCart(
            cartItemId: cartItemId,
          );
          if (showLoader) {
            LoadingDialog.hide();
          }
          if (response.status == ApiStatus.success) {
            adjustQuantity(productId, delta);
            return true;
          }
        }
        // Fallback to local removal
        if (showLoader) {
          LoadingDialog.hide();
        }
        adjustQuantity(productId, delta);
        return false;
      } else if (existingItem != null && cartItemId != null) {
        // Update existing cart item
        final response = await CartApiService.instance.updateCartItem(
          cartItemId: cartItemId,
          quantity: newQty,
        );
        if (showLoader) {
          LoadingDialog.hide();
        }
        if (response.status == ApiStatus.success) {
          adjustQuantity(productId, delta);
          return true;
        }
      } else if (delta > 0 && productSnapshot != null) {
        // Add new item to cart
        final response = await CartApiService.instance.addToCart(
          variantId: productId,
          quantity: delta,
        );
        if (showLoader) {
          LoadingDialog.hide();
        }
        if (response.status == ApiStatus.success) {
          adjustQuantity(productId, delta, productSnapshot: productSnapshot);
          return true;
        } else {
          // API validation error - do NOT add to cart
          SnackBarUtils.showSimple(
            title: 'Error',
            message: response.message.isNotEmpty
                ? response.message
                : 'Failed to add item to cart',
            color: Colors.red,
          );
          return false;
        }
      }

      // No valid operation to perform
      if (showLoader) {
        LoadingDialog.hide();
      }
      return false;
    } catch (e) {
      if (showLoader) {
        LoadingDialog.hide();
      }
      // Network error - show error, do NOT update cart
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Unable to update cart. Please check your connection.',
        color: Colors.red,
      );
      return false;
    }
  }

  /// Sync local cart with server cart
  /// Call this on app start to load cart from server
  Future<void> syncWithServer() async {
    try {
      final response = await CartApiService.instance.getCart();
      if (response.status == ApiStatus.success) {
        final serverCart = response.data;

        // Use server cart items directly (already CartItemModel)
        _items.value = serverCart.items;

        // Note: We can't build product-variant mapping from server cart items
        // because CartItemModel doesn't include productId. The mapping will be
        // built when items are added locally. The improved findCartItemByProduct
        // uses reverse mapping to find items even when variants list is empty.

        _recalcBadge();
        print('Cart synced: ${serverCart.totalItems} items loaded from server');
      }
    } catch (e) {
      print('Failed to sync cart: $e');
    }
  }
}
