import 'package:get/get.dart';
import 'package:aavak_egs/data/mock_products.dart';

class OrderItem {
  final String id;
  final String name;
  final String image;
  final DateTime deliveredDate;
  final double rating;
  final int coinsEarned;
  final bool showFullMessage;

  OrderItem({
    required this.id,
    required this.name,
    required this.image,
    required this.deliveredDate,
    required this.rating,
    required this.coinsEarned,
    this.showFullMessage = true,
  });
}

class OrdersController extends GetxController {
  final orders = <OrderItem>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    isLoading.value = true;
    try {
      // TODO: Replace with actual API call
      await Future.delayed(const Duration(milliseconds: 500));

      // Use mock products data
      final List<bool> showFullMessages = [true, false, true, false, true];

      orders.value = List.generate(
        mockProducts.length,
        (index) => OrderItem(
          id: mockProducts[index].id,
          name: mockProducts[index].title,
          image: mockProducts[index].imageUrl,
          deliveredDate: DateTime.now().subtract(Duration(days: index + 1)),
          rating: 4.0 + (index % 2) * 1.0,
          coinsEarned: (mockProducts[index].earnPoints) * (index + 1) ~/ 2,
          showFullMessage: showFullMessages[index % showFullMessages.length],
        ),
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch orders: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
