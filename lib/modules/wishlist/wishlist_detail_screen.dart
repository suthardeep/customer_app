import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'wishlist_controller.dart';
import 'package:aavak_egs/custom/product_card.dart';

class WishlistDetailScreen extends GetView<WishlistController> {
  const WishlistDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = controller;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: SimpleAppBar(title: 'Personal wishlist', showBack: true),
      body: Obx(() {
        final args = Get.arguments as Map<String, dynamic>?;
        final wishlistId = args != null && args['wishlistId'] is String
            ? args['wishlistId'] as String
            : null;

        List listProducts;
        if (wishlistId != null) {
          final found = ctrl.wishlists.where((w) => w.id == wishlistId).toList();
          if (found.isEmpty) {
            listProducts = <dynamic>[];
          } else {
            final ids = found.first.productIds;
            listProducts = ctrl.products.where((p) => ids.contains(p.id)).toList();
          }
        } else {
          listProducts = ctrl.products;
        }

        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.56,
          ),
          itemCount: listProducts.length,
          itemBuilder: (context, index) {
            final p = listProducts[index];
            return ProductCard(product: p, showDiscountInLine: false);
          },
        );
      }),
    );
  }
}
