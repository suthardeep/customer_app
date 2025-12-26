import 'package:get/get.dart';
import 'package:aavak_egs/models/product_model.dart';
import 'package:aavak_egs/models/cart_item.dart';

class CartService {
  CartService._();
  static final CartService instance = CartService._();

  final RxList<CartItem> _items = <CartItem>[].obs;
  final RxInt _badgeCount = 0.obs;

  List<CartItem> get items => _items;
  // Reactive items for UI observers
  RxList<CartItem> get rxItems => _items;

  RxInt get badgeCount => _badgeCount;

  void addProduct(Product p, {int quantity = 1}) {
    try {
      final existing = _items.firstWhere((e) => e.productId == p.id);
      existing.quantity.value = existing.quantity.value + quantity;
    } catch (_) {
      final item = CartItem(
        productId: p.id,
        title: p.title,
        imageUrl: p.imageUrl,
        price: p.price,
        mrp: p.mrp,
        initialQuantity: quantity,
      );
      _items.add(item);
    }
    _recalcBadge();
  }

  /// Adjust quantity of an existing cart item by [delta]. If item not present and
  /// delta > 0, it will create a new CartItem based on the given Product.
  void adjustQuantity(String productId, int delta, {Product? productSnapshot}) {
    try {
      final item = _items.firstWhere((e) => e.productId == productId);
      item.quantity.value = item.quantity.value + delta;
      if (item.quantity.value <= 0) {
        _items.removeWhere((i) => i.productId == productId);
      }
    } catch (_) {
      if (delta > 0 && productSnapshot != null) {
        final item = CartItem(
          productId: productSnapshot.id,
          title: productSnapshot.title,
          imageUrl: productSnapshot.imageUrl,
          price: productSnapshot.price,
          mrp: productSnapshot.mrp,
          initialQuantity: delta,
        );
        _items.add(item);
      }
    }
    _recalcBadge();
  }

  void removeProduct(String productId) {
    _items.removeWhere((p) => p.productId == productId);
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

  void _recalcBadge() {
    _badgeCount.value = _items.fold<int>(0, (sum, p) => sum + p.quantity.value);
  }
}
