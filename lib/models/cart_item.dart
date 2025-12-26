import 'package:get/get.dart';

class CartItem {
  final String productId;
  final String title;
  final String imageUrl;
  final double price;
  final double mrp;
  final RxInt quantity;

  CartItem({
    required this.productId,
    required this.title,
    required this.imageUrl,
    required this.price,
    this.mrp = 0,
    int initialQuantity = 1,
  }) : quantity = initialQuantity.obs;

  double get total => price * quantity.value;
}
