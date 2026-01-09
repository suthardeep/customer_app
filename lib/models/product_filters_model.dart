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

  factory ProductFilters.fromJson(Map<String, dynamic> json) {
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
          (json['tags'] as List<dynamic>?)?.map((t) => TagFilter.fromJson(t)).toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brands': brands.map((b) => b.toJson()).toList(),
      'priceRange': priceRange?.toJson(),
      'tags': tags.map((t) => t.toJson()).toList(),
    };
  }
}
