import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/auth/login/login_controller.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/custom/custom_text_field.dart';
import 'package:aavak_egs/custom/custom_text.dart';
import 'package:aavak_egs/const/asset_const.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoginController());

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Image.asset(
                AssetConst.appLogo,
                height: 120,
                width: 120,
              ),
              const SizedBox(height: 40),

              // Title
              const CustomText(
                text: 'Welcome',
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 8),
              const CustomText(
                text: 'Enter your phone number to continue',
                fontSize: 16,
              ),
              const SizedBox(height: 40),

              // Phone Input
              CustomTextField(
                label: 'Phone Number',
                textEditingController: controller.phoneController,
                keyboardType: TextInputType.phone,
                isFilled: true,
              ),
              const SizedBox(height: 24),

              // Send OTP Button
              Obx(
                () => CustomRaisedButton(
                  text: controller.isLoading.value ? 'Sending...' : 'Send OTP',
                  onTap: controller.isLoading.value ? () {} : controller.sendOtp,
                  isFilled: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

