import 'package:aavak_egs/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/home/home_controller.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/custom/custom_text.dart';
import 'package:aavak_egs/const/asset_const.dart';
import 'package:aavak_egs/custom/frosted_bottom_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final controller = Get.put(HomeController());
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomText(text: 'Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: controller.logout,
          ),
        ],
      ),

      // place the ExpandableFab as the Scaffold's floatingActionButton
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
            foregroundColor: const Color(0xff00AFEF),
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
                  style: TextStyle(fontSize: 10, color: Color(0xff00AFEF)),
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
            onPressed: null,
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

      body: SizedBox(
        height: Get.height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Obx(
              () => controller.isLoading.value
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Logo
                          Center(
                            child: Image.asset(
                              AssetConst.appLogo,
                              height: 100,
                              width: 100,
                            ),
                          ),
                          const SizedBox(height: 40),

                          // Phone Number
                          const CustomText(
                            text: 'Phone Number',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          const SizedBox(height: 8),
                          CustomText(text: controller.phoneNumber.value, fontSize: 18),
                          const SizedBox(height: 24),

                          // Profile Info
                          if (controller.profile.value != null) ...[
                            const CustomText(
                              text: 'User ID',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            const SizedBox(height: 8),
                            CustomText(text: controller.profile.value!.id, fontSize: 18),
                            const SizedBox(height: 24),

                            // Platforms
                            const CustomText(
                              text: 'Platforms',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            const SizedBox(height: 8),
                            ...controller.profile.value!.platforms.map(
                              (platform) => Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: CustomText(
                                  text: '${platform.platform} - ${platform.role}',
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 40),

                          const SizedBox(height: 24),

                          // Send Data to Invest Button
                          CustomRaisedButton(
                            text: 'Send Data to Invest',
                            onTap: controller.sendDataToInvest,
                            isFilled: true,
                          ),

                          const SizedBox(height: 24),

                          // Refresh Button
                          CustomRaisedButton(
                            text: 'Refresh Profile',
                            onTap: controller.loadProfile,
                            isFilled: true,
                          ),

                          // Response from Invest
                          if (controller.responseFromInvest.value.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            const CustomText(
                              text: 'Response from Invest',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            const SizedBox(height: 8),
                            CustomText(
                              text: controller.responseFromInvest.value,
                              fontSize: 14,
                            ),
                          ],
                        ],
                      ),
                    ),
            ),

            // Bottom Navigation Bar with inline button
            Positioned(
              bottom: 8,
              left: 8,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: FrostedBottomBar(
                        margin: EdgeInsets.zero,
                        items: const [
                          FrostedBottomBarItem(
                            icon: Icons.home_outlined,
                            iconSvg: AssetConst.homeIcon,
                            activeIcon: Icons.home,
                            label: 'Home',
                          ),
                          FrostedBottomBarItem(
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
                            badge: 3,
                          ),
                          FrostedBottomBarItem(
                            icon: Icons.person_outline,
                            activeIcon: Icons.person,
                            label: 'John',
                          ),
                        ],
                        currentIndex: _currentIndex,
                        onTap: (i) => setState(() => _currentIndex = i),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(height: 60, width: 60),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
