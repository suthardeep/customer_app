import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/wishlist/wishlist_controller.dart';
import 'package:aavak_egs/utils/router_utils.dart';

class WishlistScreen extends GetView<WishlistController> {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.isRegistered<WishlistController>()
        ? Get.find<WishlistController>()
        : Get.put(WishlistController(), permanent: true);
    return Scaffold(
      appBar: SimpleAppBar(title: 'Wishlist', showBack: true),
      body: Obx(() {
        final lists = ctrl.wishlists;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              SizedBox(
                height: 180,
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                  ),
                  itemBuilder: (context, index) {
                    final w = lists[index];
                    return GestureDetector(
                      onTap: () {
                        Get.toNamed(
                          RouterUtils.wishlistDetail,
                          arguments: {'wishlistId': w.id},
                        );
                      },
                      child: Container(
                        width: 220,
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: index == 0
                              ? const LinearGradient(
                                  colors: [Color(0xFF6C3BFF), Color(0xFFFF6AD5)],
                                ).colors.first
                              : Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              w.title,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Obx(
                              () => Text(
                                '${w.productIds.length} items',
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  itemCount: lists.length,
                ),
              ),
            ],
          ),
        );
      }),
      backgroundColor: Colors.white,
    );
  }
}
