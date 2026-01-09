import 'package:aavak_egs/models/catalog_models.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/models/product_model.dart';
import 'package:aavak_egs/models/subcategory.dart';

import 'package:aavak_egs/services/catalog_service.dart';
import 'package:aavak_egs/services/api/product_api_service.dart';
import 'package:aavak_egs/api/enums.dart';

class SubCategoryDetailController extends GetxController {
  final RxString title = ''.obs;
  final RxList<Product> allProducts = <Product>[].obs;
  final RxList<Product> products = <Product>[].obs;
  final RxMap<String, dynamic> appliedFilters = <String, dynamic>{}.obs;
  final RxList<SubCategory> subCategories = <SubCategory>[].obs;
  final RxInt selectedIndex = 0.obs;
  final RxBool isLoadingProducts = false.obs;
  String? categoryId;

  final ScrollController leftRailScrollController = ScrollController();

  @override
  void onReady() {
    super.onReady();
    final args = Get.arguments as Map<String, dynamic>?;
    title.value = args != null && args['title'] is String
        ? args['title'] as String
        : 'Products';

    // Extract categoryId if provided
    if (args != null && args['categoryId'] is String) {
      categoryId = args['categoryId'] as String;
    }

    final incoming = args != null && args['products'] is List<Product>
        ? (args['products'] as List<Product>)
        : <Product>[];
    if (incoming.isNotEmpty) {
      allProducts.assignAll(incoming);
      products.assignAll(allProducts);
    }

    // Load subcategories passed from previous screen; otherwise derive via CatalogService
    if (args != null && args['subCategories'] is List<SubCategory>) {
      subCategories.assignAll((args['subCategories'] as List<SubCategory>));
    } else {
      // Try to find a catalog category that contains a subcategory matching the title
      final cats = CatalogService.instance.getCategories();
      CatalogCategory? found;
      for (var c in cats) {
        if (c.subcategories.any(
          (s) => s.name.toLowerCase() == title.value.toLowerCase(),
        )) {
          found = c;
          break;
        }
      }
      if (found != null) {
        subCategories.assignAll(
          found.subcategories
              .map((s) => SubCategory(id: s.id, name: s.name, imageUrl: s.imageUrl))
              .toList(),
        );
      }
    }

    if (args != null && args['selectedIndex'] is int) {
      selectedIndex.value = args['selectedIndex'] as int;
      // Update title to selected subcategory name if available
      if (selectedIndex.value >= 0 && selectedIndex.value < subCategories.length) {
        title.value = subCategories[selectedIndex.value].name;
      }
    }

    // Load products from API if categoryId is available
    if (categoryId != null) {
      _loadProducts();
    } else if (allProducts.isEmpty) {
      // Fallback: try to load from catalog service
      try {
        if (selectedIndex.value >= 0 && selectedIndex.value < subCategories.length) {
          final subId = subCategories[selectedIndex.value].id;
          final svcProducts = CatalogService.instance.getProductsForSubcategoryId(subId);
          allProducts.assignAll(svcProducts);
          products.assignAll(allProducts);
        }
      } catch (_) {}
    }

    // Scroll to selected subcategory in left rail
    if (selectedIndex.value > 0 && subCategories.length > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToSelected();
      });
    }
  }

  void _scrollToSelected() {
    if (!leftRailScrollController.hasClients) return;
    final itemHeight = 96.0; // 80 size + 16 padding
    final offset = selectedIndex.value * itemHeight;
    final maxScroll = leftRailScrollController.position.maxScrollExtent;
    final targetOffset = offset.clamp(0.0, maxScroll);

    leftRailScrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void onClose() {
    leftRailScrollController.dispose();
    super.onClose();
  }

  /// Generate unique key for subcategory widgets
  String subcategoryKey(int index) {
    if (index < 0 || index >= subCategories.length) return '';
    final sub = subCategories[index];
    return 'subcategory-${sub.id}-$index';
  }

  /// Load products from API
  Future<void> _loadProducts() async {
    if (categoryId == null) return;

    try {
      isLoadingProducts.value = true;
      final response = await ProductApiService.instance.fetchProductsList(
        categoryId: categoryId,
        page: 1,
        pageSize: 50,
      );

      if (response.status == ApiStatus.success) {
        allProducts.assignAll(response.data.data);
        products.assignAll(allProducts);
      }
    } catch (e) {
      debugPrint('Error loading products: $e');
      // Fallback to catalog service if available
      try {
        if (selectedIndex.value >= 0 && selectedIndex.value < subCategories.length) {
          final subId = subCategories[selectedIndex.value].id;
          final svcProducts = CatalogService.instance.getProductsForSubcategoryId(subId);
          allProducts.assignAll(svcProducts);
          products.assignAll(allProducts);
        }
      } catch (_) {}
    } finally {
      isLoadingProducts.value = false;
    }
  }

  /// Select a subcategory from the left rail and update displayed products/title
  void selectSubCategory(int idx) {
    if (idx < 0 || idx >= subCategories.length) return;
    selectedIndex.value = idx;
    title.value = subCategories[idx].name;

    // Scroll to selected item
    Future.delayed(const Duration(milliseconds: 50), _scrollToSelected);

    // Load products for the selected subcategory
    _loadProducts();
  }

  void applyFilters(Map<String, dynamic> filters) {
    appliedFilters.assignAll(filters);

    List<Product> temp = List<Product>.from(allProducts);

    // Filter by brands (if provided)
    if (filters['brands'] is List) {
      final brands = (filters['brands'] as List).cast<String>();
      if (brands.isNotEmpty) {
        temp = temp
            .where(
              (p) => brands.contains(p.brand) || brands.any((b) => p.brand.contains(b)),
            )
            .toList();
      }
    }

    // Filter by price range
    if (filters['priceRange'] is List) {
      final pr = (filters['priceRange'] as List);
      if (pr.length >= 2) {
        final double start = (pr[0] as num).toDouble();
        final double end = (pr[1] as num).toDouble();
        temp = temp.where((p) => p.price >= start && p.price <= end).toList();
      }
    }

    // Ratings filter is not supported by mockProducts; leave for future

    products.assignAll(temp);
  }

  void clearFilters() {
    appliedFilters.clear();
    products.assignAll(allProducts);
  }
}
