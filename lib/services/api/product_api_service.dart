import 'package:aavak_egs/api/api.dart';
import 'package:aavak_egs/api/api_const.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/api/api_res.dart';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/models/product_model.dart';
import 'package:aavak_egs/models/product_filters_model.dart';
import 'package:aavak_egs/models/autocomplete_suggestion.dart';

/// Response model for product listing API
class ProductListResponse {
  final List<Product> data;
  final PaginationMeta meta;
  final ProductFilters filters;

  ProductListResponse({
    required this.data,
    required this.meta,
    required this.filters,
  });

  factory ProductListResponse.fromJson(Map<String, dynamic> json) {
    return ProductListResponse(
      data:
          (json['data'] as List<dynamic>?)
              ?.map((p) => Product.fromJson(p))
              .toList() ??
          [],
      meta: PaginationMeta.fromJson(json['meta'] ?? {}),
      filters: ProductFilters.fromJson(json['filters'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((p) => p.toJson()).toList(),
      'meta': meta.toJson(),
      'filters': filters.toJson(),
    };
  }
}

/// Service for product-related API calls
class ProductApiService {
  ProductApiService._();
  static final ProductApiService instance = ProductApiService._();

  /// Fetch products with pagination, filtering, and sorting
  ///
  /// Parameters:
  /// - [page]: Current page number (default: 1)
  /// - [pageSize]: Number of items per page (default: 10)
  /// - [categoryId]: Filter by category ID (optional)
  /// - [search]: Search query string for filtering products (optional)
  /// - [sortByField]: Field to sort by (default: 'createdAt')
  /// - [isAscending]: Sort order (default: false for descending)
  /// - [minPrice]: Filter by minimum price (optional)
  /// - [maxPrice]: Filter by maximum price (optional)
  /// - [brandIds]: Filter by brand IDs (optional)
  /// - [tags]: Filter by tags (optional)
  ///
  /// Returns: [ApiRes<ProductListResponse>] containing products, pagination metadata, and available filters
  ///
  /// Example:
  /// ```dart
  /// final response = await ProductApiService.instance.fetchProductsList(
  ///   page: 1,
  ///   pageSize: 20,
  ///   categoryId: '599a7c0b-a3a6-4a07-b900-799ccc3b10f6',
  ///   search: 'test',
  /// );
  ///
  /// if (response.status == ApiStatus.success) {
  ///   final products = response.data.data;
  ///   final filters = response.data.filters;
  ///   final hasNextPage = response.data.meta.hasNextPage;
  /// }
  /// ```
  Future<ApiRes<ProductListResponse>> fetchProductsList({
    int page = 1,
    int pageSize = 10,
    String? categoryId,
    String? search,
    String sortByField = 'createdAt',
    bool isAscending = false,
    double? minPrice,
    double? maxPrice,
    List<String>? brandIds,
    List<String>? tags,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'currentPage': page.toString(),
        'pageSize': pageSize.toString(),
        'sortByField': sortByField,
        'isAscending': isAscending.toString(),
        if (categoryId != null) 'categoryId': categoryId,
        if (search != null && search.isNotEmpty) 'search': search,
        if (minPrice != null) 'minPrice': minPrice.toString(),
        if (maxPrice != null) 'maxPrice': maxPrice.toString(),
        if (brandIds != null && brandIds.isNotEmpty)
          'brandIds': brandIds.join(','),
        if (tags != null && tags.isNotEmpty) 'tags': tags.join(','),
      };

      final response = await Api.client.get<ProductListResponse>(
        endPoint: ApiConst.productsList,
        queryParams: queryParams,
        cacheRes: true,
        directAssign: true,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch a single product by ID
  ///
  /// Example:
  /// ```dart
  /// final response = await ProductApiService.instance.fetchProductById(
  ///   productId: '206452a1-60ec-4259-8029-58cd88b359cd',
  /// );
  /// ```
  Future<ApiRes<Product>> fetchProductById({required String productId}) async {
    try {
      final response = await Api.client.get<Product>(
        endPoint: '${ApiConst.products}/$productId',
        cacheRes: true,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch public product details by ID
  ///
  /// This endpoint fetches detailed product information including variants, pricing, and inventory.
  ///
  /// Example:
  /// ```dart
  /// final response = await ProductApiService.instance.fetchProductDetails(
  ///   productId: '206452a1-60ec-4259-8029-58cd88b359cd',
  /// );
  /// ```
  Future<ApiRes<Product>> fetchProductDetails({
    required String productId,
  }) async {
    try {
      // Fetch as dynamic to avoid isolate parsing which breaks GetX observables
      final response = await Api.client.get<dynamic>(
        endPoint: '${ApiConst.productDetails}/$productId',
        cacheRes: false, // Disable caching for testing
        directAssign: true,
      );

      print('DEBUG Service: Response status = ${response.status}');
      print('DEBUG Service: Response message = ${response.message}');

      // Parse on main thread to preserve GetX observables
      if (response.status == ApiStatus.success) {
        try {
          print(
            'DEBUG Service: Response data type = ${response.data.runtimeType}',
          );
          print('DEBUG Service: Starting JSON parsing...');
          final product = Product.fromJson(
            response.data as Map<String, dynamic>,
          );
          print(
            'DEBUG Service: Parsing successful, product name = ${product.name}',
          );
          return ApiRes.copy(
            status: ApiStatus.success,
            message: response.message,
            d: product,
          );
        } catch (e, stackTrace) {
          print('DEBUG Service: Parsing failed with error = $e');
          print('DEBUG Service: StackTrace = $stackTrace');
          return ApiRes.copy(
            status: ApiStatus.error,
            message: 'Failed to parse product: $e',
            error: ApiError.unknown(
              title: 'Parse Error',
              message: e.toString(),
            ),
          );
        }
      }

      print('DEBUG Service: Response not successful');
      return ApiRes.copy(
        status: response.status,
        message: response.message,
        error: response.error,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Search products by query
  ///
  /// Parameters:
  /// - [query]: Search query string
  /// - [page]: Current page number (default: 1)
  /// - [pageSize]: Number of items per page (default: 10)
  ///
  /// Example:
  /// ```dart
  /// final response = await ProductApiService.instance.searchProducts(
  ///   query: 'sweater',
  /// );
  /// ```
  Future<ApiRes<ProductListResponse>> searchProducts({
    required String query,
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final queryParams = {
        'q': query,
        'page': page.toString(),
        'currentPage': page.toString(),
        'pageSize': pageSize.toString(),
      };

      final response = await Api.client.get<ProductListResponse>(
        endPoint: '${ApiConst.products}/search',
        queryParams: queryParams,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch featured products
  ///
  /// Example:
  /// ```dart
  /// final response = await ProductApiService.instance.fetchFeaturedProducts();
  /// ```
  Future<ApiRes<List<Product>>> fetchFeaturedProducts({
    int pageSize = 10,
  }) async {
    try {
      final queryParams = {'pageSize': pageSize.toString(), 'featured': 'true'};

      final response = await Api.client.get<List<Product>>(
        endPoint: '${ApiConst.products}/featured',
        queryParams: queryParams,
        cacheRes: true,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch trending products
  ///
  /// Example:
  /// ```dart
  /// final response = await ProductApiService.instance.fetchTrendingProducts();
  /// ```
  Future<ApiRes<List<Product>>> fetchTrendingProducts({
    int pageSize = 10,
  }) async {
    try {
      final queryParams = {'pageSize': pageSize.toString(), 'trending': 'true'};

      final response = await Api.client.get<List<Product>>(
        endPoint: '${ApiConst.products}/trending',
        queryParams: queryParams,
        cacheRes: true,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch autocomplete suggestions for search
  ///
  /// Parameters:
  /// - [query]: Search query string
  ///
  /// Example:
  /// ```dart
  /// final response = await ProductApiService.instance.fetchAutocomplete(
  ///   query: 'test',
  /// );
  /// ```
  Future<ApiRes<AutocompleteResponse>> fetchAutocomplete({
    required String query,
  }) async {
    try {
      final response = await Api.client.get<AutocompleteResponse>(
        endPoint: ApiConst.productsAutocomplete,
        queryParams: {'q': query},
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }
}
