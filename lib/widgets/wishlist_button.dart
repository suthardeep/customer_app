import 'package:aavak_egs/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/wishlist/wishlist_controller.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';

class WishlistButton extends StatelessWidget {
  final String productId;
  final double size;

  const WishlistButton({super.key, required this.productId, this.size = 32});

  void _openPicker(BuildContext context, WishlistController ctrl) {
    final TextEditingController titleCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: context.surfaceColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 12,
                bottom: MediaQuery.of(context).viewInsets.bottom + 12,
              ),
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 5,
                          width: 40,
                          decoration: BoxDecoration(
                            color: AppColors.borderEE,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Add to wishlist',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: () => Get.back(),
                            child: const Text(
                              'Close',
                              style: TextStyle(color: AppColors.dangerPink),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Select an existing wishlist or create a new one',
                      style: TextStyle(color: context.textColor.withOpacity(0.7)),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: titleCtrl,
                            decoration: InputDecoration(
                              hintText: 'Create new wishlist',
                              contentPadding: const EdgeInsets.symmetric(vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: context.surfaceColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            final title = titleCtrl.text.trim();
                            if (title.isEmpty) return;
                            final newList = ctrl.createWishlist(
                              title,
                              addProductId: productId,
                            );
                            Get.back();
                            SnackBarUtils.showSimple(
                              title: 'Wishlist',
                              message: 'Created "${newList.title}" and added product',
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Create'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Obx(
                      () => ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: ctrl.wishlists.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          final w = ctrl.wishlists[index];
                          final selected = w.productIds.contains(productId);
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 0,
                            ),
                            title: Text(
                              w.title,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${w.productIds.length} items',
                              style: TextStyle(color: context.textColor.withOpacity(0.7)),
                            ),
                            trailing: selected
                                ? Icon(Icons.check_circle, color: AppColors.primary)
                                : null,
                            onTap: () {
                              ctrl.toggleMembership(w.id, productId);
                              Get.back();
                              SnackBarUtils.showSimple(
                                title: 'Wishlist',
                                message: selected
                                    ? 'Removed from ${w.title}'
                                    : 'Added to ${w.title}',
                              );
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.isRegistered<WishlistController>()
        ? Get.find<WishlistController>()
        : Get.put(WishlistController(), permanent: true);
    return Obx(() {
      final inAny = ctrl.isInAnyWishlist(productId);
      return GestureDetector(
        onTap: () => _openPicker(context, ctrl),
        child: Icon(
          inAny ? Icons.favorite : Icons.favorite_border,
          color: inAny ? AppColors.favoriteBlue : AppColors.lightTextSecondary,
          size: size * 0.8,
        ),
      );
    });
  }
}
