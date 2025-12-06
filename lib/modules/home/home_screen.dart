import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/home/home_controller.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/custom/custom_text.dart';
import 'package:aavak_egs/const/asset_const.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());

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
      body: Obx(
        () => controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo
                    Center(
                      child: Image.asset(AssetConst.appLogo, height: 100, width: 100),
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
                      CustomText(text: controller.responseFromInvest.value, fontSize: 14),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
