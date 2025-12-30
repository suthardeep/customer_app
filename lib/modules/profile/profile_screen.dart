import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/utils/router_utils.dart';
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
      appBar: SimpleAppBar(title: 'Profile', showBack: true, showBottomDivider: true),
      body: SingleChildScrollView(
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
                    onTap: () => Get.toNamed(RouterUtils.cart),
                  ),
                ),
                Expanded(
                  child: ActionTile(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Wallet',
                    onTap: () => Get.snackbar('Wallet', 'Not implemented'),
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
                const Divider(height: 1),
                ProfileListTile(
                  icon: Icons.favorite_border,
                  title: 'My wishlist',
                  onTap: () => Get.toNamed(RouterUtils.wishlist),
                ),
                const Divider(height: 1),
                ProfileListTile(
                  icon: Icons.subscriptions_outlined,
                  title: 'Subscription',
                  onTap: () {},
                ),
                const Divider(height: 1),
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
                const Divider(height: 1),
                ProfileListTile(
                  icon: Icons.storefront_outlined,
                  title: 'Become a Seller',
                  onTap: () {},
                ),
                const Divider(height: 1),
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
                const Divider(height: 1),
                ProfileListTile(
                  icon: Icons.description_outlined,
                  title: 'Term & Conditions',
                  onTap: () {},
                ),
                const Divider(height: 1),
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
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(ProfileController ctrl) {
    return Container(
      color: Colors.white,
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
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade300, Colors.purple.shade300],
                  ),
                ),
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.grey[200],
                    child: Icon(Icons.person, size: 36, color: Colors.grey[700]),
                  ),
                ),
              ),
              Positioned(
                left: -6,
                top: -6,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.check, size: 14, color: Colors.white),
                ),
              ),
              Positioned(
                right: -6,
                bottom: -6,
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 4)],
                    ),
                    child: const Icon(Icons.edit, size: 16, color: Colors.black54),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ctrl.name.value,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ctrl.email.value,
                    style: const TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Completed',
                    style: TextStyle(
                      fontSize: 12,
                      color: ctrl.isCompleted.value ? Colors.green : Colors.orange,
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
