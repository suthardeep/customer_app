import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/auth/login/login_controller.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/custom/custom_text_field.dart';
import 'package:aavak_egs/custom/custom_text.dart';
import 'package:aavak_egs/const/asset_const.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoginController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                // Logo
                Image.asset(AssetConst.appLogo, height: 80, width: 80),
                const SizedBox(height: 16),

                // AAVAK Brand Name
                const CustomText(
                  text: 'AAVAK',
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                const SizedBox(height: 8),

                // Tagline
                const CustomText(
                  text: 'Earn. Grow. Secure',
                  fontSize: 14,
                  color: Color(0xFF757575),
                ),
                const SizedBox(height: 40),

                // Sign in heading
                const CustomText(
                  text: 'Sign in to your account',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.brandPrimary,
                ),
                const SizedBox(height: 32),

                // Phone Input
                CustomTextField(
                  label: 'Mobile Number',
                  textEditingController: controller.phoneController,
                  keyboardType: TextInputType.phone,
                  isFilled: false,
                  textColor: Colors.black,
                  hintText: 'Enter your Mobile',
                ),
                const SizedBox(height: 24),

                // Terms Checkbox
                Obx(
                  () => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: controller.isTermsAccepted.value,
                        onChanged: (value) {
                          controller.isTermsAccepted.value = value ?? false;
                        },
                        activeColor: AppColors.brandPrimary,
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12.0),
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(fontSize: 14, color: Colors.black87),
                              children: [
                                const TextSpan(text: "I've read and agreed to "),
                                WidgetSpan(
                                  child: GestureDetector(
                                    onTap: () {
                                      // Handle User Agreement tap
                                    },
                                    child: const Text(
                                      'User Agreement',
                                      style: TextStyle(
                                        color: AppColors.brandPrimary,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ),
                                const TextSpan(text: ' and '),
                                WidgetSpan(
                                  child: GestureDetector(
                                    onTap: () {
                                      // Handle Privacy Policy tap
                                    },
                                    child: const Text(
                                      'Privacy Policy',
                                      style: TextStyle(
                                        color: AppColors.brandPrimary,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Login Button
                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    child: CustomRaisedButton(
                      text: controller.isLoading.value ? 'Sending...' : 'Login',
                      onTap: controller.isLoading.value ? () {} : controller.sendOtp,
                      isFilled: true,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Create Account Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CustomText(
                      text: "Don't have an account? ",
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                    GestureDetector(
                      onTap: () {
                        // Handle Create Account navigation
                      },
                      child: const CustomText(
                        text: 'Create Account',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
