import 'package:get/get.dart';

class Product {
  final String id;
  final String name;
  final String brandName;
  final String brandId;
  final String? brandLogoUrl;
  final double price;
  final double mrp;
  final int discountPercent;
  final int earnCoins;
  final String? specialLabel;
  final String? deliveryBy;
  final String categoryId;
  final List<String> categoryPath;
  final List<ProductCategory> categories;
  final String thumbnailUrl;
  final double avgRating;
  final int reviewCount;
  final int soldCount;
  final bool hasVariants;
  final List<String> tags;

  // Legacy fields for backward compatibility
  @Deprecated('Use name instead')
  String get title => name;
  @Deprecated('Use brandName instead')
  String get brand => brandName;
  @Deprecated('Use thumbnailUrl instead')
  String get imageUrl => thumbnailUrl;
  @Deprecated('Use earnCoins instead')
  int get earnPoints => earnCoins;

  // Observable UI state
  final RxBool isFavorite;
  final RxBool isSelected = false.obs;
  final RxInt quantity;

  Product({
    required this.id,
    required this.name,
    required this.brandName,
    required this.brandId,
    this.brandLogoUrl,
    required this.price,
    required this.mrp,
    required this.discountPercent,
    required this.earnCoins,
    this.specialLabel,
    this.deliveryBy,
    required this.categoryId,
    required this.categoryPath,
    required this.categories,
    required this.thumbnailUrl,
    required this.avgRating,
    required this.reviewCount,
    required this.soldCount,
    required this.hasVariants,
    required this.tags,
    RxBool? isFavorite,
    int initialQuantity = 0,
  }) : isFavorite = isFavorite ?? false.obs,
       quantity = initialQuantity.obs;

  /// Create a Product from JSON
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      brandName: json['brandName'] ?? '',
      brandId: json['brandId'] ?? '',
      brandLogoUrl: json['brandLogoUrl'],
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      mrp: double.tryParse(json['mrp'].toString()) ?? 0.0,
      discountPercent: json['discountPercent'] ?? 0,
      earnCoins: json['earnCoins'] ?? 0,
      specialLabel: json['specialLabel'],
      deliveryBy: json['deliveryBy'],
      categoryId: json['categoryId'] ?? '',
      categoryPath: List<String>.from(json['categoryPath'] ?? []),
      categories:
          (json['categories'] as List<dynamic>?)
              ?.map((c) => ProductCategory.fromJson(c))
              .toList() ??
          [],
      thumbnailUrl: json['thumbnailUrl'] ?? '',
      avgRating: double.tryParse(json['avgRating'].toString()) ?? 0.0,
      reviewCount: json['reviewCount'] ?? 0,
      soldCount: json['soldCount'] ?? 0,
      hasVariants: json['hasVariants'] ?? false,
      tags: List<String>.from(json['tags'] ?? []),
    );
  }

  /// Convert Product to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brandName': brandName,
      'brandId': brandId,
      'brandLogoUrl': brandLogoUrl,
      'price': price,
      'mrp': mrp,
      'discountPercent': discountPercent,
      'earnCoins': earnCoins,
      'specialLabel': specialLabel,
      'deliveryBy': deliveryBy,
      'categoryId': categoryId,
      'categoryPath': categoryPath,
      'categories': categories.map((c) => c.toJson()).toList(),
      'thumbnailUrl': thumbnailUrl,
      'avgRating': avgRating,
      'reviewCount': reviewCount,
      'soldCount': soldCount,
      'hasVariants': hasVariants,
      'tags': tags,
    };
  }
}

class ProductCategory {
  final String id;
  final String name;

  ProductCategory({required this.id, required this.name});

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(id: json['id'] ?? '', name: json['name'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
}
