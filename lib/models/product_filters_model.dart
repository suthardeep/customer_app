/// Brand filter model
class BrandFilter {
  final String id;
  final String name;
  final String? logoUrl;
  final int count;

  BrandFilter({required this.id, required this.name, this.logoUrl, required this.count});

  factory BrandFilter.fromJson(Map<String, dynamic> json) {
    return BrandFilter(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      logoUrl: json['logoUrl'],
      count: json['count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'logoUrl': logoUrl, 'count': count};
  }
}

/// Price range filter model
class PriceRangeFilter {
  final double min;
  final double max;

  PriceRangeFilter({required this.min, required this.max});

  factory PriceRangeFilter.fromJson(Map<String, dynamic> json) {
    return PriceRangeFilter(
      min: double.tryParse(json['min'].toString()) ?? 0.0,
      max: double.tryParse(json['max'].toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'min': min, 'max': max};
  }
}

/// Tag filter model
class TagFilter {
  final String tag;
  final int count;

  TagFilter({required this.tag, required this.count});

  factory TagFilter.fromJson(Map<String, dynamic> json) {
    return TagFilter(tag: json['tag'] ?? '', count: json['count'] ?? 0);
  }

  Map<String, dynamic> toJson() {
    return {'tag': tag, 'count': count};
  }
}

/// Product filters response model
class ProductFilters {
  final List<BrandFilter> brands;
  final PriceRangeFilter? priceRange;
  final List<TagFilter> tags;

  ProductFilters({required this.brands, this.priceRange, required this.tags});

  factory ProductFilters.fromJson(dynamic json) {
    // Handle both old format (with brands/priceRange/tags keys) and new format (array of filters)
    if (json is List<dynamic>) {
      // New API format: array of filter objects
      final brands = <BrandFilter>[];
      PriceRangeFilter? priceRange;
      final tags = <TagFilter>[];

      for (final filter in json) {
        final id = filter['id'] as String?;
        if (id == 'brandId') {
          // Extract brands from options
          if (filter['options'] is List) {
            brands.addAll(
              (filter['options'] as List).map(
                (opt) => BrandFilter(
                  id: opt['value'] ?? '',
                  name: opt['label'] ?? '',
                  count: opt['count'] ?? 0,
                ),
              ),
            );
          }
        } else if (id == 'price') {
          // Price range filter
          priceRange = PriceRangeFilter(
            min: double.tryParse(filter['min']?.toString() ?? '0') ?? 0.0,
            max: double.tryParse(filter['max']?.toString() ?? '0') ?? 0.0,
          );
        } else if (id == 'tags' || id == 'size' || id == 'color') {
          // Tags and other options
          if (filter['options'] is List) {
            tags.addAll(
              (filter['options'] as List).map(
                (opt) => TagFilter(tag: opt['label'] ?? '', count: opt['count'] ?? 0),
              ),
            );
          }
        }
      }

      return ProductFilters(brands: brands, priceRange: priceRange, tags: tags);
    } else if (json is Map<String, dynamic>) {
      // Old API format
      return ProductFilters(
        brands:
            (json['brands'] as List<dynamic>?)
                ?.map((b) => BrandFilter.fromJson(b))
                .toList() ??
            [],
        priceRange: json['priceRange'] != null
            ? PriceRangeFilter.fromJson(json['priceRange'])
            : null,
        tags:
            (json['tags'] as List<dynamic>?)
                ?.map((t) => TagFilter.fromJson(t))
                .toList() ??
            [],
      );
    } else {
      return ProductFilters(brands: [], priceRange: null, tags: []);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'brands': brands.map((b) => b.toJson()).toList(),
      'priceRange': priceRange?.toJson(),
      'tags': tags.map((t) => t.toJson()).toList(),
    };
  }
}
