import 'package:aavak_egs/utils/extension.dart';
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
      body: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: Get.height,
          child: Column(
            children: [
              // Top hero image similar to design screenshot
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
                child: Image.asset(
                  AssetConst.onboardingBg,
                  height: Get.height * 0.44,
                  width: double.infinity,
                  alignment: Alignment(0, -0.6),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: Get.height * 0.4,
                    color: const Color(0xFFF0F0F0),
                    child: const Icon(Icons.image, size: 64, color: Colors.grey),
                  ),
                ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Spacer(),
                      // Logo placed below hero image
                      // SvgPicture.asset(
                      //   AssetConst.onlyLogoColorSvg,
                      //   height: 45,
                      //   placeholderBuilder: (context) => const SizedBox(height: 45),
                      // ),
                      // 10.g,
                      // SvgPicture.asset(
                      //   AssetConst.onlyLogoTextSvg,
                      //   height: 32,
                      //   width: 150,
                      //   placeholderBuilder: (context) =>
                      //       const SizedBox(height: 32, width: 150),
                      // ),
                      // 24.g,
                      // Sign in heading
                      const CustomText(
                        text: 'Sign in to your account',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff008CBF),
                      ),
                      24.g,

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: 'Mobile Number',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xff575757),
                          ),
                          // Phone Input
                          CustomTextField(
                            label: null,
                            textEditingController: controller.phoneController,
                            keyboardType: TextInputType.phone,
                            isFilled: false,
                            borderColor: Colors.grey,
                            textColor: Colors.black,
                            hintText: 'Enter your Mobile number',
                          ),
                        ],
                      ),
                      18.g,

                      // Terms Checkbox
                      Obx(
                        () => Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Checkbox(
                              value: controller.isTermsAccepted.value,
                              onChanged: (value) {
                                controller.isTermsAccepted.value = value ?? false;
                              },
                              activeColor: AppColors.brandPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6.0),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                            Expanded(
                              child: RichText(
                                textAlign: TextAlign.start,
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF757575),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  children: [
                                    const TextSpan(text: "I've read and agreed to "),
                                    const TextSpan(
                                      text: "User Agreement",
                                      style: TextStyle(
                                        color: AppColors.brandPrimary,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const TextSpan(text: ' and '),
                                    const TextSpan(
                                      text: "Privacy Policy.",
                                      style: TextStyle(
                                        color: AppColors.brandPrimary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      18.g,

                      // Login Button
                      Obx(
                        () => CustomRaisedButton(
                          text: controller.isLoading.value ? 'Sending...' : 'Login',
                          onTap: controller.isLoading.value ? () {} : controller.sendOtp,
                          width: double.infinity,
                          bgColor: AppColors.brandPrimary,
                          textColor: Colors.white,
                          border: 10,
                        ),
                      ),
                      18.g,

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
                            onTap: controller.navigateToSignUp,
                            child: const CustomText(
                              text: 'Create Account',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.brandPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              20.g,
            ],
          ),
        ),
      ),
    );
  }
}
