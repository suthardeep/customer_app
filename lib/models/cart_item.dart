import 'package:get/get.dart';

class CartItemModel {
  final String id;
  final String variantId;
  late final RxInt quantity;
  final String price;
  final double subtotal;
  final String productName;
  final String? productImage;
  final int earnCoins;
  final bool inStock;

  CartItemModel({
    required this.id,
    required this.variantId,
    required int quantity,
    required this.price,
    required this.subtotal,
    required this.productName,
    this.productImage,
    required this.earnCoins,
    required this.inStock,
  }) {
    this.quantity = quantity.obs;
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] as String? ?? '',
      variantId: json['variantId'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 1,
      price: json['price'] as String? ?? '0',
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      productName: json['productName'] as String? ?? '',
      productImage: json['productImage'] as String?,
      earnCoins: json['earnCoins'] as int? ?? 0,
      inStock: json['inStock'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'variantId': variantId,
      'quantity': quantity,
      'price': price,
      'subtotal': subtotal,
      'productName': productName,
      'productImage': productImage,
      'earnCoins': earnCoins,
      'inStock': inStock,
    };
  }

  double get priceValue => double.tryParse(price) ?? 0.0;

  // Alias for compatibility with CartService
  String get productId => variantId;
  String get title => productName;
  String get imageUrl => productImage ?? '';
  double get mrp => priceValue; // Use price as MRP for now
  double get total => priceValue * quantity.value;
}

class CartModel {
  final String id;
  final List<CartItemModel> items;
  final int totalItems;
  final double totalAmount;

  CartModel({
    required this.id,
    required this.items,
    required this.totalItems,
    required this.totalAmount,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: json['id'] as String? ?? '',
      items:
          (json['items'] as List<dynamic>?)
              ?.map((item) => CartItemModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      totalItems: json['totalItems'] as int? ?? 0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((item) => item.toJson()).toList(),
      'totalItems': totalItems,
      'totalAmount': totalAmount,
    };
  }

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;
}
