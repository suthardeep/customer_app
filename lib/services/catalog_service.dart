import 'package:aavak_egs/data/mock_catalog.dart';
import 'package:aavak_egs/data/mock_products.dart';
import 'package:aavak_egs/models/product_model.dart';
import 'package:aavak_egs/models/catalog_models.dart';

/// Service for mock catalog data (products, reviews, etc.)
/// For API-based categories, use CategoryApiService instead
class CatalogService {
  CatalogService._();
  static final CatalogService instance = CatalogService._();

  List<CatalogCategory> getCategories() => mockCatalog;

  CatalogCategory? getCategoryById(String id) {
    try {
      return mockCatalog.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  List<CatalogSubcategory> getSubcategoriesForCategoryId(String categoryId) {
    final cat = getCategoryById(categoryId);
    return cat?.subcategories ?? [];
  }

  CatalogSubcategory? getSubcategoryById(String id) {
    for (var c in mockCatalog) {
      try {
        return c.subcategories.firstWhere((s) => s.id == id);
      } catch (_) {}
    }
    return null;
  }

  List<Product> getProductsForSubcategoryId(String subcategoryId) {
    final sub = getSubcategoryById(subcategoryId);
    if (sub == null) return [];
    final ids = sub.productIds;
    return mockProducts.where((p) => ids.contains(p.id)).toList();
  }

  List<ProductReview> getReviewsForProduct(String productId) {
    return mockProductReviews[productId] ?? [];
  }

  List<Product> getFeaturedProducts() {
    // TODO: Implement when product API is available
    return mockProducts.where((p) => p.tags.contains('featured')).toList();
  }

  List<Product> getTrendingProducts() {
    // TODO: Implement when product API is available
    return mockProducts.where((p) => p.tags.contains('trending')).toList();
  }

  List<Product> getLimitedEditionProducts() {
    // TODO: Implement when product API is available
    return [];
  }
}
