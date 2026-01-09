import 'package:aavak_egs/api/api.dart';
import 'package:aavak_egs/api/api_const.dart';
import 'package:aavak_egs/api/api_res.dart';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/models/category_tree_model.dart';

/// Service for category-related API calls
class CategoryApiService {
  CategoryApiService._();
  static final CategoryApiService instance = CategoryApiService._();

  /// Fetch categories tree with pagination from API
  ///
  /// Returns the full response with nested category data
  ///
  /// Parameters:
  /// - [page]: Current page number (default: 1)
  /// - [pageSize]: Number of items per page (default: 10)
  /// - [sortByField]: Field to sort by (default: 'createdAt')
  /// - [isAscending]: Sort order (default: false for descending)
  ///
  /// Example:
  /// ```dart
  /// final response = await CategoryApiService.instance.fetchCategoriesTree(
  ///   page: 1,
  ///   pageSize: 20,
  /// );
  ///
  /// if (response.status == ApiStatus.success) {
  ///   CategoryTreeResponse data = response.data;
  ///   print('Total categories: ${data.totalRows}');
  ///   print('Has next page: ${data.hasNextPage}');
  /// }
  /// ```
  Future<ApiRes<CategoryTreeResponse>> fetchCategoriesTree({
    int page = 1,
    int pageSize = 10,
    String sortByField = 'createdAt',
    bool isAscending = false,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'currentPage': page.toString(),
        'pageSize': pageSize.toString(),
        'sortByField': sortByField,
        'isAscending': isAscending.toString(),
      };

      final response = await Api.client.get<CategoryTreeResponse>(
        endPoint: ApiConst.categoriesTree,
        queryParams: queryParams,
        cacheRes: true,
        directAssign: true,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch categories and return as a flat list with pagination metadata
  ///
  /// This is a convenience method that extracts the data array from
  /// the tree response and returns it as ApiRes<List<CategoryTree>>
  ///
  /// Parameters:
  /// - [page]: Current page number (default: 1)
  /// - [pageSize]: Number of items per page (default: 10)
  /// - [sortByField]: Field to sort by (default: 'createdAt')
  /// - [isAscending]: Sort order (default: false for descending)
  ///
  /// Example:
  /// ```dart
  /// final response = await CategoryApiService.instance.fetchCategoriesList(
  ///   page: 1,
  ///   pageSize: 20,
  /// );
  ///
  /// if (response.status == ApiStatus.success) {
  ///   List<CategoryTree> categories = response.data;
  ///
  ///   // Access pagination metadata
  ///   if (response.paginationMeta != null) {
  ///     print('Current page: ${response.paginationMeta!.currentPage}');
  ///     print('Has next: ${response.paginationMeta!.hasNextPage}');
  ///   }
  /// }
  /// ```
  Future<ApiRes<List<CategoryTree>>> fetchCategoriesList({
    int page = 1,
    int pageSize = 10,
    String sortByField = 'createdAt',
    bool isAscending = false,
  }) async {
    try {
      final response = await fetchCategoriesTree(
        page: page,
        pageSize: pageSize,
        sortByField: sortByField,
        isAscending: isAscending,
      );

      if (response.status == ApiStatus.success) {
        return ApiRes<List<CategoryTree>>.copy(
          status: ApiStatus.success,
          message: response.message,
          d: response.data.data,
          paginationMeta: PaginationMeta(
            currentPage: response.data.currentPage,
            pageSize: response.data.pageSize,
            currentRows: response.data.data.length,
            totalRows: response.data.totalRows,
            totalPages: response.data.totalPages,
            hasPrevPage: response.data.hasPrevPage,
            hasNextPage: response.data.hasNextPage,
          ),
        );
      } else {
        return ApiRes<List<CategoryTree>>.copy(
          status: response.status,
          message: response.message,
          error: response.error,
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch a single category by ID
  ///
  /// TODO: Implement when API endpoint is available
  /// Expected endpoint: GET /api/v1/categories/public/{id}
  Future<ApiRes<CategoryTree>> fetchCategoryById(String categoryId) async {
    throw UnimplementedError('fetchCategoryById not yet implemented');
    // Implementation:
    // final response = await Api.client.get<CategoryTree>(
    //   endPoint: '${ApiConst.categoriesTree}/$categoryId',
    //   directAssign: true,
    // );
    // return response;
  }

  /// Search categories by name or slug
  ///
  /// TODO: Implement when API endpoint is available
  /// Expected endpoint: GET /api/v1/categories/public/search?q={query}
  Future<ApiRes<List<CategoryTree>>> searchCategories({
    required String query,
    int page = 1,
    int pageSize = 10,
  }) async {
    throw UnimplementedError('searchCategories not yet implemented');
    // Implementation:
    // final queryParams = {
    //   'q': query,
    //   'page': page.toString(),
    //   'pageSize': pageSize.toString(),
    // };
    //
    // final response = await Api.client.get<List<CategoryTree>>(
    //   endPoint: '${ApiConst.categoriesTree}/search',
    //   queryParams: queryParams,
    // );
    // return response;
  }
}
