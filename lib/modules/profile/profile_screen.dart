import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/profile/profile_controller.dart';
import './profile_components.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController());

    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: SimpleAppBar(title: 'Profile', showBack: false, showBottomDivider: true),
      body: RefreshIndicator(
        onRefresh: () => ctrl.fetchProfileData(),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileHeader(ctrl),
        
              const SizedBox(height: 18),
        
              Row(
                children: [
                  Expanded(
                    child: ActionTile(
                      icon: Icons.shopping_bag_outlined,
                      label: 'My order',
                      onTap: () => Get.toNamed(RouterUtils.orders),
                    ),
                  ),
                  Expanded(
                    child: ActionTile(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Wallet',
                      onTap: () => Get.toNamed(RouterUtils.wallet),
                    ),
                  ),
                ],
              ).paddingSymmetric(horizontal: 12),
        
              const SizedBox(height: 18),
        
              OptionsCard(
                title: 'Account',
                children: [
                  ProfileListTile(
                    icon: Icons.location_on_outlined,
                    title: 'Address',
                    onTap: () {},
                  ),
                  const DividerLine(),
                  ProfileListTile(
                    icon: Icons.favorite_border,
                    title: 'My wishlist',
                    onTap: () => Get.toNamed(RouterUtils.wishlist),
                  ),
                  const DividerLine(),
                  ProfileListTile(
                    icon: Icons.subscriptions_outlined,
                    title: 'Subscription',
                    onTap: () {},
                  ),
                  const DividerLine(),
                  ProfileListTile(
                    icon: Icons.feedback_outlined,
                    title: 'Feedback & Suggestion',
                    onTap: () {},
                  ),
                ],
              ),
        
              const SizedBox(height: 12),
              OptionsCard(
                title: 'Earn & Grow',
                children: [
                  ProfileListTile(
                    icon: Icons.design_services_outlined,
                    title: 'Studio',
                    onTap: () {},
                  ),
        
                  const DividerLine(),
                  ProfileListTile(
                    icon: Icons.storefront_outlined,
                    title: 'Become a Seller',
                    onTap: () {},
                  ),
                  const DividerLine(),
                  ProfileListTile(icon: Icons.link, title: 'Referral link', onTap: () {}),
                ],
              ),
        
              const SizedBox(height: 12),
              OptionsCard(
                title: 'Discount',
                children: [
                  ProfileListTile(
                    icon: Icons.local_offer_outlined,
                    title: 'Coupons',
                    onTap: () {},
                  ),
                ],
              ),
        
              const SizedBox(height: 12),
              OptionsCard(
                title: 'Help Center',
                children: [
                  ProfileListTile(
                    icon: Icons.support_agent_outlined,
                    title: 'Support',
                    onTap: () {},
                  ),
                  const DividerLine(),
                  ProfileListTile(
                    icon: Icons.description_outlined,
                    title: 'Term & Conditions',
                    onTap: () {},
                  ),
                  const DividerLine(),
                  ProfileListTile(
                    icon: Icons.feedback_outlined,
                    title: 'Feedback & Suggestion',
                    onTap: () {},
                  ),
                ],
              ),
        
              const SizedBox(height: 18),
        
              Center(
                child: GestureDetector(
                  onTap: () => ctrl.logout(),
                  child: const Text(
                    'Logout',
                    style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(ProfileController ctrl) {
    return Container(
      color: AppColors.lightSurface,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [AppColors.info, AppColors.primary]),
                ),
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.lightSurface,
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.lightBackground,
                    child: Obx(() {
                      final img = ctrl.profileImage.value;
                      if (img.isNotEmpty) {
                        return ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: img,
                            fit: BoxFit.cover,
                            width: 64,
                            height: 64,
                            placeholder: (context, url) => Container(
                              color: AppColors.lightBackground,
                              child: const Icon(
                                Icons.person,
                                size: 36,
                                color: AppColors.lightTextSecondary,
                              ),
                            ),
                            errorWidget: (context, url, error) => const Icon(
                              Icons.person,
                              size: 36,
                              color: AppColors.lightTextSecondary,
                            ),
                          ),
                        );
                      }
                      return const Icon(
                        Icons.person,
                        size: 36,
                        color: AppColors.lightTextSecondary,
                      );
                    }),
                  ),
                ),
              ),
              Positioned(
                left: -6,
                top: -6,
                child: Obx(
                  () => ctrl.isCompleted.value
                      ? Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.lightOnPrimary, width: 2),
                          ),
                          child: const Icon(
                            Icons.check,
                            size: 14,
                            color: AppColors.lightOnPrimary,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              Positioned(
                right: -6,
                bottom: -6,
                child: GestureDetector(
                  onTap: () => Get.toNamed(RouterUtils.profileEdit),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: AppColors.lightBackground, blurRadius: 4),
                      ],
                    ),
                    child: const Icon(Icons.edit, size: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Obx(
              () => ctrl.isLoading.value
                  ? const Center(
                      child: SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ctrl.name.value.isEmpty ? 'Guest User' : ctrl.name.value,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          ctrl.email.value.isEmpty && ctrl.mobile.value.isNotEmpty
                              ? ctrl.mobile.value
                              : ctrl.email.value,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.lightTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          ctrl.isCompleted.value ? 'Completed' : 'Incomplete',
                          style: TextStyle(
                            fontSize: 12,
                            color: ctrl.isCompleted.value
                                ? AppColors.success
                                : AppColors.accent,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
