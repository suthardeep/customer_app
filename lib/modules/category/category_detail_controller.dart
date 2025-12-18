import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/data/mock_categories.dart';
import 'package:aavak_egs/data/mock_products.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/models/subcategory.dart';

class CategoryDetailController extends GetxController {
  RxList<Category> categories = <Category>[].obs;
  final RxInt selectedCategoryIndex = 0.obs;
  final RxInt selectedSubCategoryIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    categories.value = args != null && args['categories'] is List<Category>
        ? (args['categories'] as List<Category>)
        : mockCategories;
    final idx = args != null && args['index'] is int ? args['index'] as int : 0;
    selectedCategoryIndex.value = idx;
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
      selectedCategoryIndex.value = index;
      selectedSubCategoryIndex.value = 0;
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
    if (index < 0 || index >= subCategories.length) return;
    selectedSubCategoryIndex.value = index;

    final sub = subCategories[index];

    // Navigate to subcategory detail screen with title, subcategories and sample products
    Get.toNamed(
      RouterUtils.subCategoryDetail,
      arguments: {
        'title': sub.name,
        'products': mockProducts,
        'subCategories': subCategories,
        'selectedIndex': index,
      },
    );
  }

  // Example subcategories and products for demo
  final List<SubCategory> subCategories = [
    SubCategory(
      id: 's1',
      name: 'Cleansers & Face Wash',
      imageUrl: 'https://picsum.photos/500/500?image=101',
    ),
    SubCategory(
      id: 's2',
      name: 'Toners & Mists',
      imageUrl: 'https://picsum.photos/500/500?image=102',
    ),
    SubCategory(
      id: 's3',
      name: 'Sunscreen& Sunblocks',
      imageUrl: 'https://picsum.photos/500/500?image=103',
    ),
    SubCategory(
      id: 's4',
      name: 'Moisturizers & Creams',
      imageUrl: 'https://picsum.photos/500/500?image=104',
    ),
    SubCategory(
      id: 's5',
      name: 'Facemasks & Packs',
      imageUrl: 'https://picsum.photos/500/500?image=108',
    ),
    SubCategory(
      id: 's6',
      name: 'Serums & Essences',
      imageUrl: 'https://picsum.photos/500/500?image=106',
    ),
  ];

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
