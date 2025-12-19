class CatalogSubcategory {
  final String id;
  final String name;
  final String imageUrl;
  final List<String> productIds;

  const CatalogSubcategory({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.productIds = const [],
  });
}

class CatalogCategory {
  final String id;
  final String name;
  final String imageUrl;
  final List<CatalogSubcategory> subcategories;

  const CatalogCategory({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.subcategories = const [],
  });
}

class ProductReview {
  final String id;
  final String productId;
  final String author;
  final int rating;
  final DateTime date;
  final String title;
  final String body;
  final List<String> mediaUrls;

  const ProductReview({
    required this.id,
    required this.productId,
    required this.author,
    required this.rating,
    required this.date,
    required this.title,
    required this.body,
    this.mediaUrls = const [],
  });
}
