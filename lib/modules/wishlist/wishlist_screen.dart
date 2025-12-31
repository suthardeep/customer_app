import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
      backgroundColor: AppColors.white,
      appBar: SimpleAppBar(title: 'Wishlist', showBack: true),
      body: Obx(() {
        final lists = ctrl.wishlists;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.75,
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
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      color: AppColors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6,
                              childAspectRatio: 1,
                              padding: EdgeInsets.zero,
                              children: List.generate(4, (i) {
                                final pid = i < w.productIds.length
                                    ? w.productIds[i]
                                    : null;
                                final prod = pid != null
                                    ? ctrl.products.firstWhere(
                                        (p) => p.id == pid,
                                        orElse: () => ctrl.products.first,
                                      )
                                    : null;
                                if (prod != null) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: CachedNetworkImage(
                                      imageUrl: prod.imageUrl,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) =>
                                          Container(color: AppColors.lightBackground),
                                      errorWidget: (context, url, error) =>
                                          Container(color: AppColors.lightBackground),
                                    ),
                                  );
                                }
                                return Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.lightBackground,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 8),
                            // fixed title area to avoid Expanded overflow
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  w.title,
                                  style: const TextStyle(
                                    color: AppColors.black,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Obx(
                                  () => Text(
                                    '${w.productIds.length} items',
                                    style: const TextStyle(
                                      color: AppColors.lightTextSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                itemCount: lists.length,
              ),
            ],
          ),
        );
      }),
    );
  }
}
