import 'package:get/get.dart';

class Product {
  final String id;
  final String title;
  final String brand;
  final String description;
  final String imageUrl;
  final double price;
  final double mrp;
  final int discountPercent;
  final int earnPoints;
  final bool isLimitedEdition;
  final bool featured;
  final bool trending;
  final RxBool isFavorite;
  final RxBool isSelected = false.obs;
  final RxInt quantity;

  Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.mrp,
    required this.discountPercent,
    required this.earnPoints,
    required this.isLimitedEdition,
    this.featured = false,
    this.trending = false,
    RxBool? isFavorite,
    int initialQuantity = 0,
  }) : isFavorite = isFavorite ?? false.obs,
       quantity = initialQuantity.obs;
}
