/// Category model for API tree response with nested children support
class CategoryTree {
  final String id;
  final String name;
  final String slug;
  final String? parentId;
  final String fullPath;
  final int level;
  final String? image;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<CategoryTree> children;

  CategoryTree({
    required this.id,
    required this.name,
    required this.slug,
    this.parentId,
    required this.fullPath,
    required this.level,
    this.image,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
    this.children = const [],
  });

  factory CategoryTree.fromJson(Map<String, dynamic> json) {
    return CategoryTree(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      parentId: json['parentId'] as String?,
      fullPath: json['fullPath'] as String,
      level: json['level'] as int,
      image: json['image'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      children: (json['children'] as List<dynamic>?)
              ?.map((child) => CategoryTree.fromJson(child as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'parentId': parentId,
      'fullPath': fullPath,
      'level': level,
      'image': image,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'children': children.map((child) => child.toJson()).toList(),
    };
  }

  /// Get all subcategories (children at any level) as a flat list
  List<CategoryTree> getAllSubcategories() {
    final List<CategoryTree> allSubs = [];
    for (final child in children) {
      allSubs.add(child);
      allSubs.addAll(child.getAllSubcategories());
    }
    return allSubs;
  }

  /// Get only direct children (level + 1)
  List<CategoryTree> getDirectChildren() {
    return children;
  }

  /// Check if category has any children
  bool get hasChildren => children.isNotEmpty;

  /// Get total count of all nested children
  int get totalChildrenCount {
    int count = children.length;
    for (final child in children) {
      count += child.totalChildrenCount;
    }
    return count;
  }
}

/// Wrapper for paginated category response
class CategoryTreeResponse {
  final List<CategoryTree> data;
  final int currentPage;
  final int pageSize;
  final int totalRows;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPrevPage;

  CategoryTreeResponse({
    required this.data,
    required this.currentPage,
    required this.pageSize,
    required this.totalRows,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory CategoryTreeResponse.fromJson(Map<String, dynamic> json) {
    final dataList = (json['data'] as List<dynamic>?)
            ?.map((item) => CategoryTree.fromJson(item as Map<String, dynamic>))
            .toList() ??
        [];

    return CategoryTreeResponse(
      data: dataList,
      currentPage: json['currentPage'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 10,
      totalRows: json['totalRows'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 1,
      hasNextPage: json['hasNextPage'] as bool? ?? false,
      hasPrevPage: json['hasPrevPage'] as bool? ?? false,
    );
  }
}
