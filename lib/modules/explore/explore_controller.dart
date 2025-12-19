import 'package:get/get.dart';
import 'package:aavak_egs/data/mock_products.dart';
import 'package:aavak_egs/models/product_model.dart';

class ExploreController extends GetxController {
  final RxList<Product> products = <Product>[].obs;
  final RxString query = ''.obs;
  final RxMap<String, dynamic> appliedFilters = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null && args['query'] is String) {
      query.value = args['query'] as String;
    }
    // Load products (in real app you'd call API)
    products.assignAll(mockProducts);
  }

  void applyFilters(Map<String, dynamic> filters) {
    appliedFilters.assignAll(filters);
    // For demo: no complex filtering; you can implement filtering logic here
  }

  void search(String q) {
    query.value = q;
    // For demo: naive local filter by title/brand
    if (q.trim().isEmpty) {
      products.assignAll(mockProducts);
      return;
    }

    final term = q.toLowerCase();
    final filtered = mockProducts.where((p) {
      return p.title.toLowerCase().contains(term) || p.brand.toLowerCase().contains(term);
    }).toList();

    products.assignAll(filtered);
  }
}
