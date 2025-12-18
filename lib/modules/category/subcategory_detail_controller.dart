import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/data/mock_products.dart';
import 'package:aavak_egs/models/subcategory.dart';

import 'package:aavak_egs/data/mock_categories.dart';

class SubCategoryDetailController extends GetxController {
  final RxString title = ''.obs;
  final RxList<Product> allProducts = <Product>[].obs;
  final RxList<Product> products = <Product>[].obs;
  final RxMap<String, dynamic> appliedFilters = <String, dynamic>{}.obs;
  final RxList<SubCategory> subCategories = <SubCategory>[].obs;
  final RxInt selectedIndex = 0.obs;

  @override
  void onReady() {
    super.onReady();
    final args = Get.arguments as Map<String, dynamic>?;
    title.value = args != null && args['title'] is String
        ? args['title'] as String
        : 'Products';
    final incoming = args != null && args['products'] is List<Product>
        ? (args['products'] as List<Product>)
        : mockProducts;
    allProducts.assignAll(incoming);
    products.assignAll(allProducts);

    // Load subcategories passed from previous screen, or fall back to mockCategories
    if (args != null && args['subCategories'] is List<SubCategory>) {
      subCategories.assignAll((args['subCategories'] as List<SubCategory>));
    } else {
      // convert mock categories to subcategory-like items if needed
      subCategories.assignAll(
        mockCategories
            .map(
              (c) =>
                  SubCategory(id: c.name, name: c.name, imageUrl: c.imageUrl),
            )
            .toList(),
      );
    }

    if (args != null && args['selectedIndex'] is int) {
      selectedIndex.value = args['selectedIndex'] as int;
      // Update title to selected subcategory name if available
      if (selectedIndex.value >= 0 &&
          selectedIndex.value < subCategories.length) {
        title.value = subCategories[selectedIndex.value].name;
      }
    }
    // Ensure selected subcategory is visible in left rail
    Future.delayed(const Duration(milliseconds: 100), () {
      if (selectedIndex.value >= 0 &&
          selectedIndex.value < subCategories.length) {
        final key = GlobalObjectKey(subCategories[selectedIndex.value].id);
        final ctx = key.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 300),
            alignment: 0.5,
          );
        }
      }
    });
  }

  /// Select a subcategory from the left rail and update displayed products/title
  void selectSubCategory(int idx) {
    if (idx < 0 || idx >= subCategories.length) return;
    selectedIndex.value = idx;
    title.value = subCategories[idx].name;
    // Ensure the selected subcategory is visible in the left rail
    Future.delayed(const Duration(milliseconds: 50), () {
      final key = GlobalObjectKey(subCategories[selectedIndex.value].id);
      final ctx = key.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 300),
          alignment: 0.5,
        );
      }
    });
    // In a real app: load products for this subcategory. For demo, keep same list.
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
              (p) =>
                  brands.contains(p.brand) ||
                  brands.any((b) => p.brand.contains(b)),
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
