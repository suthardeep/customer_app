import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:aavak_egs/data/mock_products.dart';
import 'package:aavak_egs/models/product_model.dart';

class SearchScreenController extends GetxController {
  final TextEditingController searchTextController = TextEditingController();

  final RxList<String> recentSearches = <String>[
    "Wired Earphone",
    "Raincoat",
    "Wipes",
    "Handwash",
    "Biscuit",
    "Bajali wafer",
    "Bottle",
  ].obs;

  final RxList<Product> recentlyViewed = <Product>[].obs;

  final RxList<Product> trending = <Product>[].obs;

  @override
  void onInit() {
    super.onInit();
    // seed with sample data
    recentlyViewed.assignAll(mockProducts.take(6).toList());
    trending.assignAll(mockProducts.where((p) => p.tags.contains('trending')).toList());
  }

  void clearRecentSearches() => recentSearches.clear();

  void addRecentSearch(String q) {
    if (q.trim().isEmpty) return;
    recentSearches.remove(q);
    recentSearches.insert(0, q);
    // keep a reasonable limit
    if (recentSearches.length > 12) recentSearches.removeLast();
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }
}
