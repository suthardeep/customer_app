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
  final List<String> mediaUrls;
  final double avgRating;
  final int reviewCount;
  final int soldCount;
  final bool hasVariants;
  final List<ProductVariant> variants;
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
    List<String>? mediaUrls,
    required this.avgRating,
    required this.reviewCount,
    required this.soldCount,
    required this.hasVariants,
    List<ProductVariant>? variants,
    required this.tags,
    RxBool? isFavorite,
    int initialQuantity = 0,
  }) : mediaUrls = mediaUrls ?? [thumbnailUrl],
       variants = variants ?? [],
       isFavorite = isFavorite ?? false.obs,
       quantity = initialQuantity.obs;

  /// Create a Product from JSON
  /// Note: This factory is called from an isolate during API parsing,
  /// so it cannot use GetX observables (.obs) which require main thread context
  factory Product.fromJson(Map<String, dynamic> json) {
    // Handle both list API format (price/mrp) and detail API format (minPrice/maxPrice)
    final double productPrice = json['price'] != null
        ? double.tryParse(json['price'].toString()) ?? 0.0
        : double.tryParse(json['minPrice']?.toString() ?? '0') ?? 0.0;

    final double productMrp = json['mrp'] != null
        ? double.tryParse(json['mrp'].toString()) ?? 0.0
        : double.tryParse(json['maxPrice']?.toString() ?? '0') ?? 0.0;

    // Handle both thumbnailUrl and mediaUrls (use first image from mediaUrls if available)
    String thumbnail = json['thumbnailUrl'] ?? '';
    List<String> media = [];

    if (json['mediaUrls'] != null && (json['mediaUrls'] as List).isNotEmpty) {
      media = List<String>.from(json['mediaUrls']);
      if (thumbnail.isEmpty) {
        thumbnail = media.first;
      }
    } else if (thumbnail.isNotEmpty) {
      media = [thumbnail];
    }

    // Calculate discount percent if not provided
    int discount = json['discountPercent'] ?? 0;
    if (discount == 0 && productMrp > 0 && productPrice > 0) {
      discount = (((productMrp - productPrice) / productMrp) * 100).round();
    }

    // Parse categories safely
    List<ProductCategory> categoriesList = [];
    if (json['categories'] is List) {
      categoriesList = (json['categories'] as List<dynamic>)
          .map((c) => ProductCategory.fromJson(c as Map<String, dynamic>))
          .toList();
    }

    // Parse categoryPath safely
    List<String> categoryPathList = [];
    if (json['categoryPath'] is List) {
      categoryPathList = List<String>.from(json['categoryPath']);
    }

    // Parse tags safely
    List<String> tagsList = [];
    if (json['tags'] is List) {
      tagsList = List<String>.from(json['tags']);
    }

    // Parse variants safely
    List<ProductVariant> variantsList = [];
    if (json['variants'] is List) {
      variantsList = (json['variants'] as List<dynamic>)
          .map((v) => ProductVariant.fromJson(v as Map<String, dynamic>))
          .toList();
    }

    return Product(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      brandName: json['brandName'] ?? '',
      brandId: json['brandId'] ?? '',
      brandLogoUrl: json['brandLogoUrl'],
      price: productPrice,
      mrp: productMrp,
      discountPercent: discount,
      earnCoins: json['earnCoins'] ?? 0,
      specialLabel: json['specialLabel'],
      deliveryBy: json['deliveryBy'],
      categoryId: json['categoryId'] ?? '',
      categoryPath: categoryPathList,
      categories: categoriesList,
      thumbnailUrl: thumbnail,
      mediaUrls: media,
      avgRating: double.tryParse(json['avgRating']?.toString() ?? '0') ?? 0.0,
      reviewCount: json['reviewCount'] ?? 0,
      soldCount: json['soldCount'] ?? 0,
      hasVariants: json['hasVariants'] ?? false,
      variants: variantsList,
      tags: tagsList,
      // Don't initialize observables here - they're created in constructor
      // because this factory runs in an isolate during API parsing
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
      'mediaUrls': mediaUrls,
      'avgRating': avgRating,
      'reviewCount': reviewCount,
      'soldCount': soldCount,
      'hasVariants': hasVariants,
      'variants': variants.map((v) => v.toJson()).toList(),
      'tags': tags,
    };
  }
}

class ProductVariant {
  final String id;
  final String aavakSku;
  final Map<String, dynamic> attributes; // e.g., {"size": "XL", "color": "#556B2F"}
  final double mrp;
  final double sellingPrice;
  final int aavakCoinsPrice;
  final int earnCoins;
  final int quantity;
  final String? targetAge;
  final String? targetGender;
  final List<String> mediaUrls;
  final String productImage;

  ProductVariant({
    required this.id,
    required this.aavakSku,
    required this.attributes,
    required this.mrp,
    required this.sellingPrice,
    required this.aavakCoinsPrice,
    required this.earnCoins,
    required this.quantity,
    this.targetAge,
    this.targetGender,
    required this.mediaUrls,
    required this.productImage,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['id'] ?? '',
      aavakSku: json['aavakSku'] ?? '',
      attributes: Map<String, dynamic>.from(json['attributes'] ?? {}),
      mrp: double.tryParse(json['mrp']?.toString() ?? '0') ?? 0.0,
      sellingPrice: double.tryParse(json['sellingPrice']?.toString() ?? '0') ?? 0.0,
      aavakCoinsPrice: json['aavakCoinsPrice'] ?? 0,
      earnCoins: json['earnCoins'] ?? 0,
      quantity: json['quantity'] ?? 0,
      targetAge: json['targetAge'],
      targetGender: json['targetGender'],
      mediaUrls: json['mediaUrls'] != null ? List<String>.from(json['mediaUrls']) : [],
      productImage: json['productImage'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'aavakSku': aavakSku,
      'attributes': attributes,
      'mrp': mrp,
      'sellingPrice': sellingPrice,
      'aavakCoinsPrice': aavakCoinsPrice,
      'earnCoins': earnCoins,
      'quantity': quantity,
      'targetAge': targetAge,
      'targetGender': targetGender,
      'mediaUrls': mediaUrls,
      'productImage': productImage,
    };
  }

  /// Get display name for this variant (e.g., "XL - Olive")
  String get displayName {
    final parts = <String>[];
    if (attributes['size'] != null) parts.add(attributes['size'].toString());
    if (attributes['color'] != null) {
      // If color is hex, skip displaying it (it will be shown as color swatch)
      final color = attributes['color'].toString();
      if (!color.startsWith('#')) {
        parts.add(color);
      }
    }
    return parts.isEmpty ? aavakSku : parts.join(' - ');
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
