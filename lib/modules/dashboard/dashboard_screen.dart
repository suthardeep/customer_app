import 'dart:io';

import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:aavak_egs/const/asset_const.dart';
import 'package:aavak_egs/custom/frosted_bottom_bar.dart';
import 'package:aavak_egs/modules/dashboard/dashboard_controller.dart';
import 'package:aavak_egs/services/cart_service.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButtonLocation: ExpandableFab.location,
      floatingActionButton: ExpandableFab(
        type: ExpandableFabType.up,
        elevation: 0,
        childrenAnimation: ExpandableFabAnimation.none,
        distance: 70,
        overlayStyle: ExpandableFabOverlayStyle(
          color: Colors.black.withAlphaOpacity(0.3),
        ),
        openButtonBuilder: RotateFloatingActionButtonBuilder(
          child: SvgPicture.asset(
            AssetConst.menuIcon,
            height: 24,
            width: 24,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
          fabSize: ExpandableFabSize.regular,
          foregroundColor: Colors.white,
          backgroundColor: Colors.black,
          shape: const CircleBorder(),
          elevation: 0,
        ),
        closeButtonBuilder: RotateFloatingActionButtonBuilder(
          child: SvgPicture.asset(
            AssetConst.menuIcon,
            height: 24,
            width: 24,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
          fabSize: ExpandableFabSize.regular,
          foregroundColor: Colors.white,
          backgroundColor: Colors.black,
          shape: const CircleBorder(),
          elevation: 0,
        ),
        children: [
          FloatingActionButton(
            heroTag: null,
            onPressed: null,
            foregroundColor: AppColors.accentBorder,
            backgroundColor: Colors.black,
            shape: const CircleBorder(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(AssetConst.onlyLogoColorSvg, height: 20, width: 20),
                const SizedBox(height: 4),
                const Text(
                  'EGS',
                  style: TextStyle(fontSize: 10, color: AppColors.accentBorder),
                ),
              ],
            ),
          ),
          FloatingActionButton(
            heroTag: null,
            onPressed: null,
            foregroundColor: Colors.black,
            backgroundColor: Colors.white,
            shape: const CircleBorder(side: BorderSide(color: Color(0xffBABABA))),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(AssetConst.protectLogo, height: 20, width: 20),
                const SizedBox(height: 4),
                const Text('Protect', style: TextStyle(fontSize: 10)),
              ],
            ),
          ),
          FloatingActionButton(
            heroTag: null,
            onPressed: controller.sendDataToInvest,
            foregroundColor: Colors.black,
            backgroundColor: Colors.white,
            shape: const CircleBorder(side: BorderSide(color: Color(0xffBABABA))),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(AssetConst.fintechLogo, height: 20, width: 20),
                const SizedBox(height: 4),
                const Text('Fintech', style: TextStyle(fontSize: 10)),
              ],
            ),
          ),
        ],
      ),

      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: Obx(() {
          return Stack(
            key: ValueKey<int>(controller.currentIndex.value),
            children: [
              controller.getChild(),
              Positioned(
                left: 0,
                right: 0,
                bottom: Platform.isAndroid ? 8 : 0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Obx(() {
                        final cartCount = CartService.instance.badgeCount.value;
                        return Expanded(
                          child: FrostedBottomBar(
                            margin: EdgeInsets.zero,
                            items: [
                              const FrostedBottomBarItem(
                                icon: Icons.home_outlined,
                                iconSvg: AssetConst.homeIcon,
                                activeIcon: Icons.home,
                                label: 'Home',
                              ),
                              const FrostedBottomBarItem(
                                icon: Icons.explore_outlined,
                                iconSvg: AssetConst.compassIcon,
                                activeIcon: Icons.explore,
                                label: 'Explore',
                              ),
                              FrostedBottomBarItem(
                                icon: Icons.shopping_cart_outlined,
                                iconSvg: AssetConst.cartIcon,
                                activeIcon: Icons.shopping_cart,
                                label: 'Cart',
                                badge: cartCount,
                              ),
                              FrostedBottomBarItem(
                                icon: Icons.person_outline,
                                activeIcon: Icons.person,
                                label: controller.currentUser.value.name.isNotEmpty
                                    ? controller.currentUser.value.name.split(' ').first
                                    : 'Profile',
                                customIconBuilder: (context, isSelected) {
                                  return Obx(() {
                                    final imgUrl =
                                        controller.currentUser.value.profileImageUrl ??
                                        '';
                                    if (imgUrl.isNotEmpty) {
                                      return Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: isSelected
                                              ? Border.all(
                                                  color: AppColors.brandPrimary,
                                                  width: 2,
                                                )
                                              : null,
                                        ),
                                        child: ClipOval(
                                          child: CachedNetworkImage(
                                            imageUrl: imgUrl,
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) => Icon(
                                              Icons.person,
                                              size: 16,
                                              color: AppColors.lightTextSecondary,
                                            ),
                                            errorWidget: (context, url, error) => Icon(
                                              Icons.person,
                                              size: 16,
                                              color: AppColors.lightTextSecondary,
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                    return Icon(
                                      isSelected ? Icons.person : Icons.person_outline,
                                      size: 24,
                                      color: isSelected
                                          ? AppColors.brandPrimary
                                          : const Color(0xFF8E8E93),
                                    );
                                  });
                                },
                              ),
                            ],
                            currentIndex: controller.currentIndex.value,
                            onTap: (i) {
                              if (i == 1) {
                                Get.toNamed(RouterUtils.categoryDetail);
                              } else if (i == 2) {
                                // open cart screen
                                if (cartCount > 0) {
                                  Get.toNamed(RouterUtils.cart);
                                } else {
                                  SnackBarUtils.showSimple(
                                    title: 'Cart is empty',
                                    message:
                                        'Please add items to the cart before proceeding.',
                                  );
                                }
                              } else {
                                controller.currentIndex.value = i;
                              }
                            },
                          ),
                        );
                      }),
                      const SizedBox(width: 12),
                      SizedBox(height: 60, width: 60),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
