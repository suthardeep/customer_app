import 'package:aavak_egs/models/product_model.dart';

/// Arguments for ProductDetailScreen navigation
class ProductDetailArguments {
  /// Product ID to fetch details for
  final String? productId;

  /// Pre-loaded product object (optional)
  final Product? product;

  const ProductDetailArguments({
    this.productId,
    this.product,
  }) : assert(
          productId != null || product != null,
          'Either productId or product must be provided',
        );

  /// Create arguments from product ID
  factory ProductDetailArguments.fromId(String productId) {
    return ProductDetailArguments(productId: productId);
  }

  /// Create arguments from product object
  factory ProductDetailArguments.fromProduct(Product product) {
    return ProductDetailArguments(product: product);
  }
}
