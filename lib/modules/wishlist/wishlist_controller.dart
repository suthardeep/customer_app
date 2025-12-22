import 'package:get/get.dart';
import 'package:aavak_egs/data/mock_products.dart';

class Product {
  final String id;
  final String title;
  final String brand;
  final String imageUrl;
  final double price;
  final double? oldPrice;

  Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.imageUrl,
    required this.price,
    this.oldPrice,
  });
}

class WishlistModel {
  final String id;
  final String title;
  final RxList<String> productIds;

  WishlistModel({required this.id, required this.title, List<String>? productIds})
    : productIds = (productIds ?? []).obs;
}

class WishlistController extends GetxController {
  // Use existing app product data
  final products = mockProducts.obs;

  // Mock wishlists
  final wishlists = <WishlistModel>[
    WishlistModel(id: 'w1', title: 'All Collection', productIds: ['p1', 'p3']),
    WishlistModel(id: 'w2', title: 'Birthday picks', productIds: ['p2']),
  ].obs;

  // Returns true if product exists in any wishlist
  bool isInAnyWishlist(String productId) {
    return wishlists.any((w) => w.productIds.contains(productId));
  }

  // Add product to a wishlist
  void addToWishlist(String wishlistId, String productId) {
    final w = wishlists.firstWhere(
      (e) => e.id == wishlistId,
      orElse: () => throw Exception('Wishlist not found'),
    );
    if (!w.productIds.contains(productId)) w.productIds.add(productId);
    update();
  }

  // Remove product from a wishlist
  void removeFromWishlist(String wishlistId, String productId) {
    final w = wishlists.firstWhere(
      (e) => e.id == wishlistId,
      orElse: () => throw Exception('Wishlist not found'),
    );
    w.productIds.remove(productId);
    update();
  }

  // Toggle membership in a specific wishlist
  void toggleMembership(String wishlistId, String productId) {
    final w = wishlists.firstWhere((e) => e.id == wishlistId);
    if (w.productIds.contains(productId)) {
      w.productIds.remove(productId);
    } else {
      w.productIds.add(productId);
    }
    update();
  }

  /// Create a new wishlist. If [addProductId] is provided, the product is added to the new list.
  WishlistModel createWishlist(String title, {String? addProductId}) {
    final id = 'w${DateTime.now().millisecondsSinceEpoch}';
    final newList = WishlistModel(
      id: id,
      title: title,
      productIds: addProductId != null ? [addProductId] : [],
    );
    wishlists.add(newList);
    update();
    return newList;
  }
}
