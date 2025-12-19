import 'package:aavak_egs/data/mock_categories.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
// categories are sourced from CatalogService
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/models/subcategory.dart';
import 'package:aavak_egs/services/catalog_service.dart';

class CategoryDetailController extends GetxController {
  RxList<Category> categories = <Category>[].obs;
  final RxInt selectedCategoryIndex = 0.obs;
  final RxInt selectedSubCategoryIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    // Load canonical categories from CatalogService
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
    // mark first subcategory selected by default
    if (subCategories.isNotEmpty) {
      for (var i = 0; i < subCategories.length; i++) {
        subCategories[i].isSelected.value = i == selectedSubCategoryIndex.value;
      }
    }
    Future.delayed(Duration(milliseconds: 300), () {
      final val = GlobalObjectKey(currentCategory.name).currentContext;
      if (val != null) {
        Scrollable.ensureVisible(
          val,
          duration: Duration(milliseconds: 300),
          alignment: 0.5,
        );
      }
    });
  }

  Category get currentCategory => categories[selectedCategoryIndex.value];

  void selectCategoryByIndex(int index) {
    if (index >= 0 && index < categories.length) {
      final catalogCats = CatalogService.instance.getCategories();
      selectedCategoryIndex.value = index;
      selectedSubCategoryIndex.value = 0;
      // update subcategories for newly selected category (must exist)
      final selectedCat = catalogCats[selectedCategoryIndex.value];
      subCategories.assignAll(
        selectedCat.subcategories
            .map((s) => SubCategory(id: s.id, name: s.name, imageUrl: s.imageUrl))
            .toList(),
      );
      // mark selection
      for (var i = 0; i < subCategories.length; i++) {
        subCategories[i].isSelected.value = i == selectedSubCategoryIndex.value;
      }
      // Ensure the newly selected category is visible in the left rail
      Future.delayed(const Duration(milliseconds: 50), () {
        final ctx = GlobalObjectKey(currentCategory.name).currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 300),
            alignment: 0.5,
          );
        }
      });
    }
  }

  void openSubCategory(int index) {
    // Validate
    if (index < 0) return;
    selectedSubCategoryIndex.value = index;

    final catalogCats = CatalogService.instance.getCategories();
    final selectedCat = catalogCats[selectedCategoryIndex.value];
    if (index >= selectedCat.subcategories.length) return;

    final sub = selectedCat.subcategories[index];
    final productsToPass = CatalogService.instance.getProductsForSubcategoryId(sub.id);
    final subsToPass = selectedCat.subcategories
        .map((s) => SubCategory(id: s.id, name: s.name, imageUrl: s.imageUrl))
        .toList();

    // update selection flags
    for (var i = 0; i < subCategories.length; i++) {
      subCategories[i].isSelected.value = i == index;
    }

    final selectedTitle = subsToPass[index].name;

    Get.toNamed(
      RouterUtils.subCategoryDetail,
      arguments: {
        'title': selectedTitle,
        'products': productsToPass,
        'subCategories': subsToPass,
        'selectedIndex': index,
      },
    );
  }

  // subcategories for the selected category (must be populated from CatalogService)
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
