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
    RxBool? isFavorite,
    int initialQuantity = 0,
  }) : isFavorite = isFavorite ?? false.obs,
       quantity = initialQuantity.obs;
}

final List<Product> mockProducts = [
  Product(
    id: 'p1',
    title: 'Casual Men Shirt',
    brand: 'Brand A',
    description: 'Comfort fit casual shirt',
    imageUrl: 'https://picsum.photos/500/500?image=101',
    price: 799.0,
    mrp: 999.0,
    discountPercent: 20,
    earnPoints: 20,
    isLimitedEdition: false,
  ),
  Product(
    id: 'p2',
    title: 'Running Shoes',
    brand: 'Brand B',
    description: 'Lightweight running shoes',
    imageUrl: 'https://picsum.photos/500/500?image=102',
    price: 1299.0,
    mrp: 1699.0,
    discountPercent: 24,
    earnPoints: 40,
    isLimitedEdition: true,
  ),
  Product(
    id: 'p3',
    title: 'Wireless Earbuds',
    brand: 'Brand C',
    description: 'Noise cancelling earbuds',
    imageUrl: 'https://picsum.photos/500/500?image=103',
    price: 1999.0,
    mrp: 2499.0,
    discountPercent: 20,
    earnPoints: 60,
    isLimitedEdition: false,
  ),
  Product(
    id: 'p4',
    title: 'Organic Face Wash',
    brand: 'Brand D',
    description: 'Gentle daily face wash',
    imageUrl: 'https://picsum.photos/500/500?image=104',
    price: 249.0,
    mrp: 299.0,
    discountPercent: 17,
    earnPoints: 5,
    isLimitedEdition: true,
  ),
  Product(
    id: 'p5',
    title: 'Kids Toy Car',
    brand: 'Brand E',
    description: 'Battery operated toy car',
    imageUrl: 'https://picsum.photos/500/500?image=1',
    price: 499.0,
    mrp: 699.0,
    discountPercent: 28,
    earnPoints: 10,
    isLimitedEdition: false,
  ),
];
