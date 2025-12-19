import 'package:aavak_egs/data/mock_catalog.dart';
import 'package:aavak_egs/data/mock_products.dart';
import 'package:aavak_egs/models/product_model.dart';
import 'package:aavak_egs/models/catalog_models.dart';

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
    return mockProducts.where((p) => p.featured).toList();
  }

  List<Product> getTrendingProducts() {
    return mockProducts.where((p) => p.trending).toList();
  }

  List<Product> getLimitedEditionProducts() {
    return mockProducts.where((p) => p.isLimitedEdition).toList();
  }
}
