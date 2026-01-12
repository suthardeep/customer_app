import 'package:aavak_egs/api/api.dart';
import 'package:aavak_egs/api/api_const.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/api/api_res.dart';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/data/mock_categories.dart';
import 'package:aavak_egs/models/category_tree_model.dart';
import 'package:aavak_egs/models/subcategory.dart';
import 'package:aavak_egs/services/catalog_service.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CategoryDetailController extends GetxController {
  // UI display categories (simple model for left rail)
  RxList<Category> categories = <Category>[].obs;

  // Full API category tree data with children
  final RxList<CategoryTree> categoryTreeData = <CategoryTree>[].obs;

  final RxInt selectedCategoryIndex = 0.obs;
  final RxInt selectedSubCategoryIndex = 0.obs;

  // Pagination state
  final RxBool isLoadingCategories = false.obs;
  final RxBool hasMoreCategories = true.obs;
  int currentCategoryPage = 1;
  final int categoryPageSize = 20;

  // API state
  final Rx<ApiRes<CategoryTreeResponse>> categoriesRes = Rx(ApiRes.loading());

  @override
  void onInit() {
    super.onInit();
    loadInitialCategories();
  }

  /// Load initial categories from API
  Future<void> loadInitialCategories() async {
    categoriesRes.value = ApiRes.loading();
    isLoadingCategories.value = true;
    currentCategoryPage = 1;

    try {
      final response = await Api.client.get<CategoryTreeResponse>(
        endPoint: ApiConst.categoriesTree,
        queryParams: {
          'page': currentCategoryPage.toString(),
          'currentPage': currentCategoryPage.toString(),
          'pageSize': categoryPageSize.toString(),
          'sortByField': 'createdAt',
          'isAscending': 'false',
        },
        cacheRes: true,
        directAssign: true,
        getCacheData: (value) {
          if (value.status == ApiStatus.success) {
            _assignCategories(value.data);
            categoriesRes.value = value;
          }
        },
      );

      categoriesRes.value = response;

      if (response.status == ApiStatus.success) {
        _assignCategories(response.data);

        // Handle initial selection
        final args = Get.arguments as Map<String, dynamic>?;
        final idx = args != null && args['index'] is int ? args['index'] as int : 0;
        selectedCategoryIndex.value = (idx >= 0 && idx < categories.length) ? idx : 0;

        // Load subcategories for selected category
        _loadSubcategoriesForSelected();
      }
    } catch (e) {
      debugPrint('Error loading categories: $e');
      // Fallback to mock data if API fails
      _loadMockCategories();
      categoriesRes.value = ApiRes.copy(
        status: ApiStatus.error,
        message: 'Failed to load categories: $e',
        error: ApiError.unknown(title: 'Network Error', message: e.toString()),
      );
    } finally {
      isLoadingCategories.value = false;
    }
  }

  /// Load more categories (pagination)
  Future<void> loadMoreCategories() async {
    if (isLoadingCategories.value || !hasMoreCategories.value) return;

    isLoadingCategories.value = true;
    currentCategoryPage++;

    try {
      final response = await Api.client.get<CategoryTreeResponse>(
        endPoint: ApiConst.categoriesTree,
        queryParams: {
          'page': currentCategoryPage.toString(),
          'currentPage': currentCategoryPage.toString(),
          'pageSize': categoryPageSize.toString(),
          'sortByField': 'createdAt',
          'isAscending': 'false',
        },
        cacheRes: true,
        directAssign: true,
      );

      if (response.status == ApiStatus.success) {
        final data = response.data;
        categoryTreeData.addAll(data.data);
        categories.addAll(
          data.data.map((c) => Category(name: c.name, imageUrl: c.image ?? '')).toList(),
        );
        hasMoreCategories.value = data.hasNextPage;
      }
    } catch (e) {
      debugPrint('Error loading more categories: $e');
      currentCategoryPage--; // Revert page on error
    } finally {
      isLoadingCategories.value = false;
    }
  }

  /// Fallback to mock data if API fails
  void _loadMockCategories() {
    final catalogCats = CatalogService.instance.getCategories();
    categories.value = catalogCats
        .map((c) => Category(name: c.name, imageUrl: c.imageUrl))
        .toList();

    final args = Get.arguments as Map<String, dynamic>?;
    final idx = args != null && args['index'] is int ? args['index'] as int : 0;
    selectedCategoryIndex.value = (idx >= 0 && idx < categories.length) ? idx : 0;

    // populate subcategories for the selected category
    final selectedCat = catalogCats[selectedCategoryIndex.value];
    subCategories.assignAll(
      selectedCat.subcategories
          .map((s) => SubCategory(id: s.id, name: s.name, imageUrl: s.imageUrl))
          .toList(),
    );

    if (subCategories.isNotEmpty) {
      for (var i = 0; i < subCategories.length; i++) {
        subCategories[i].isSelected.value = i == selectedSubCategoryIndex.value;
      }
    }
  }

  void _assignCategories(CategoryTreeResponse data) {
    categoryTreeData.value = data.data;
    categories.value = data.data
        .map((c) => Category(name: c.name, imageUrl: c.image ?? ''))
        .toList();
    hasMoreCategories.value = data.hasNextPage;
  }

  /// Load subcategories for currently selected category
  void _loadSubcategoriesForSelected() {
    if (categoryTreeData.isEmpty) return;

    if (selectedCategoryIndex.value < categoryTreeData.length) {
      final selectedCat = categoryTreeData[selectedCategoryIndex.value];

      // Get direct children as subcategories
      subCategories.assignAll(
        selectedCat.children
            .map(
              (child) =>
                  SubCategory(id: child.id, name: child.name, imageUrl: child.image),
            )
            .toList(),
      );

      // Mark first subcategory selected by default
      selectedSubCategoryIndex.value = 0;
      for (var i = 0; i < subCategories.length; i++) {
        subCategories[i].isSelected.value = i == selectedSubCategoryIndex.value;
      }
    }
  }

  Category? get currentCategory =>
      categories.isNotEmpty ? categories[selectedCategoryIndex.value] : null;

  /// Unique key for category widgets to avoid duplicate GlobalKeys
  String categoryKey(int index) {
    if (index < 0 || index >= categories.length) return '';

    if (categoryTreeData.isNotEmpty && index < categoryTreeData.length) {
      return 'category-${categoryTreeData[index].id}';
    }

    return 'category-$index-${categories[index].name}';
  }

  String get selectedCategoryKey =>
      categories.isNotEmpty ? categoryKey(selectedCategoryIndex.value) : '';

  void selectCategoryByIndex(int index) {
    if (index < 0 || index >= categories.length) return;

    selectedCategoryIndex.value = index;
    selectedSubCategoryIndex.value = 0;

    // Check if we have API data
    if (categoryTreeData.isNotEmpty && index < categoryTreeData.length) {
      // Use API data
      final selectedCat = categoryTreeData[index];
      subCategories.assignAll(
        selectedCat.children
            .map(
              (child) =>
                  SubCategory(id: child.id, name: child.name, imageUrl: child.image),
            )
            .toList(),
      );
    } else {
      // Fallback to mock data
      final catalogCats = CatalogService.instance.getCategories();
      if (index < catalogCats.length) {
        final selectedCat = catalogCats[index];
        subCategories.assignAll(
          selectedCat.subcategories
              .map((s) => SubCategory(id: s.id, name: s.name, imageUrl: s.imageUrl))
              .toList(),
        );
      }
    }

    // mark selection
    for (var i = 0; i < subCategories.length; i++) {
      subCategories[i].isSelected.value = i == selectedSubCategoryIndex.value;
    }

    // Ensure the newly selected category is visible in the left rail
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 50), () {
        final key = selectedCategoryKey;
        if (key.isEmpty) return;
        final ctx = GlobalObjectKey(key).currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 300),
            alignment: 0.5,
          );
        }
      });
    });
  }

  void openSubCategory(int index) {
    // Validate
    if (index < 0 || index >= subCategories.length) return;
    selectedSubCategoryIndex.value = index;

    // Get subcategory data
    final selectedSubCat = subCategories[index];

    // For now, try to get products from mock data if available
    // TODO: Update this to fetch products from API when product API is available
    final productsToPass = CatalogService.instance.getProductsForSubcategoryId(
      selectedSubCat.id,
    );

    // update selection flags
    for (var i = 0; i < subCategories.length; i++) {
      subCategories[i].isSelected.value = i == index;
    }

    final selectedTitle = selectedSubCat.name;

    // Get the current category ID to pass for API calls
    String? catId;
    if (categoryTreeData.isNotEmpty &&
        selectedCategoryIndex.value < categoryTreeData.length) {
      catId = categoryTreeData[selectedCategoryIndex.value].id;
    }

    Get.toNamed(
      RouterUtils.subCategoryDetail,
      arguments: {
        'title': selectedTitle,
        'products': productsToPass,
        'subCategories': subCategories.toList(),
        'selectedIndex': index,
        'categoryId': catId,
      },
    );
  }

  // subcategories for the selected category (populated from API or mock data)
  RxList<SubCategory> subCategories = <SubCategory>[].obs;

  // // Map subcategory name -> list of Product (uses existing Product model from mock_products)
  // final Map<String, List<Product>> productsBySubCategory = {
  //   'Cleansers & Face Wash': [mockProducts[3]],
  //   'Toners & Mists': [mockProducts[3]],
  //   'Sunscreen& Sunblocks': [mockProducts[3]],
  //   'Moisturizers & Creams': [mockProducts[3]],
  //   'Facemasks & Packs': [mockProducts[4]],
  //   'Serums & Essences': [mockProducts[2]],
  // };
}
