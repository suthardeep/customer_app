import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:aavak_egs/data/mock_products.dart';
import 'package:aavak_egs/models/product_model.dart';

class ProductDetailController extends GetxController {
  late Product product;

  // Image carousel
  final RxList<String> images = <String>[].obs;
  late PageController pageController;
  final RxInt currentImageIndex = 0.obs;

  // UI state
  final RxInt selectedColorIndex = 0.obs;
  final RxInt selectedSizeIndex = 0.obs;
  final RxInt quantity = 1.obs;
  final RxBool isExpanded = true.obs;
  final RxBool isSellerDetailsExpanded = true.obs;

  // Product options
  final List<String> colors = ['White', 'Beige', 'Pink', 'Blue'];
  final List<Map<String, dynamic>> sizes = [
    {'label': '1 Pack (25 wipes)', 'price': 89.00, 'mrp': 157.00},
    {'label': '2 Pack (50 wipes)', 'price': 156.00, 'mrp': 314.00},
  ];

  // Offers
  final List<Map<String, String>> offers = [
    {
      'title': 'Available Offers & Coupons',
      'description': 'Buy for ₹999 + cashback',
      'badge': 'Apply',
    },
    {
      'title': 'Available Offers & Coupons',
      'description': 'MX Credit Cards',
      'badge': 'Apply',
    },
    {
      'title': 'Get 3 for ₹99 + rewards',
      'description': 'MX Credit Cards',
      'badge': 'Apply',
    },
  ];

  // Sample reviews
  final RxDouble rating = 4.0.obs;
  final RxInt totalReviews = 2154.obs;
  // Cart state
  final RxBool inCart = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Get product from arguments
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null && args['product'] is Product) {
      product = args['product'] as Product;
    } else {
      // Fallback to first mock product if no argument passed
      product = mockProducts.first;
    }
    // Initialize images for carousel; use product image as primary
    images.assignAll([
      product.imageUrl,
      // add a couple of placeholder variants (picsum) for demo
      'https://picsum.photos/800/600?image=10',
      'https://picsum.photos/800/600?image=20',
      'https://picsum.photos/800/600?image=30',
    ]);

    pageController = PageController(viewportFraction: 0.88);
    pageController.addListener(() {
      final page = pageController.hasClients ? pageController.page ?? 0.0 : 0.0;
      currentImageIndex.value = page.round();
    });
  }

  void selectColor(int index) {
    selectedColorIndex.value = index;
  }

  void selectSize(int index) {
    selectedSizeIndex.value = index;
  }

  void incrementQuantity() {
    quantity.value++;
  }

  void decrementQuantity() {
    if (quantity.value > 1) {
      quantity.value--;
    } else {
      inCart.value = false;
    }
  }

  void toggleDescription() {
    isExpanded.value = !isExpanded.value;
  }

  void toggleSellerDetails() {
    isSellerDetailsExpanded.value = !isSellerDetailsExpanded.value;
  }

  void createAffiliate() {
    SnackBarUtils.showSimple(
      title: 'Create Affiliate',
      message: 'Affiliate link creation coming soon!',
    );
  }

  void addToCart() {
    inCart.value = true;
    SnackBarUtils.showSimple(
      title: 'Added to Cart',
      message: '${product.title} added to cart',
    );
  }

  void buyNow() {
    SnackBarUtils.showSimple(title: 'Buy Now', message: 'Proceeding to checkout...');
  }

  double get currentPrice => sizes[selectedSizeIndex.value]['price'];
  double get currentMrp => sizes[selectedSizeIndex.value]['mrp'];
  int get discountPercent => (((currentMrp - currentPrice) / currentMrp) * 100).round();
}
