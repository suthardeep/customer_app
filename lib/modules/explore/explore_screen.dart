import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/custom/filter_bar.dart';
import 'package:aavak_egs/custom/product_card.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/explore/explore_controller.dart';

class ExploreScreen extends GetView<ExploreController> {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: SimpleAppBar(
          titleWidget: Obx(
            () => Text(
              controller.query.value.isEmpty
                  ? 'Explore'
                  : 'Showing results for "${controller.query.value}"',
              style: const TextStyle(color: Colors.black),
            ),
          ),
          showBack: false,
          actions: [
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.favorite_border),
              color: Colors.black,
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.search),
              color: Colors.black,
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.only(left: 16.0, right: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FilterBar(onApply: (filters) => controller.applyFilters(filters)),
              const SizedBox(height: 12),
              Expanded(
                child: Obx(
                  () => GridView.builder(
                    padding: EdgeInsets.zero,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.55,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemCount: controller.products.length,
                    itemBuilder: (context, index) {
                      final p = controller.products[index];
                      return GestureDetector(
                        onTap: () => Get.toNamed(
                          RouterUtils.productDetail,
                          arguments: {'product': p},
                        ),
                        child: ProductCard(product: p),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
