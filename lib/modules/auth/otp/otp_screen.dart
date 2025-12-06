import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:aavak_egs/modules/auth/otp/otp_controller.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/custom/custom_text.dart';
import 'package:aavak_egs/const/asset_const.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  String _maskPhoneNumber(String phone) {
    if (phone.length <= 3) return phone;
    final countryCode = phone.substring(0, phone.length - 3);
    final lastThree = phone.substring(phone.length - 3);
    return '$countryCode${'X' * (phone.length - countryCode.length - 3)}$lastThree';
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OtpController());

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

                // Verify OTP heading
                const CustomText(
                  text: 'Verify OTP',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.brandPrimary,
                ),
                const SizedBox(height: 24),

                // Instruction text
                Obx(
                  () => CustomText(
                    text:
                        "We've sent you a 6-digit verification code to your mobile number${_maskPhoneNumber(controller.phoneNumber.value)}",
                    fontSize: 14,
                    color: Colors.black87,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 40),

                // OTP Input
                PinCodeTextField(
                  appContext: context,
                  length: 6,
                  controller: controller.otpController,
                  keyboardType: TextInputType.number,
                  pinTheme: PinTheme(
                    shape: PinCodeFieldShape.box,
                    borderRadius: BorderRadius.circular(8),
                    fieldHeight: 50,
                    fieldWidth: 50,
                    activeFillColor: Colors.white,
                    inactiveFillColor: Colors.white,
                    selectedFillColor: Colors.white,
                    activeColor: AppColors.brandPrimary,
                    inactiveColor: const Color(0xFFE0E0E0),
                    selectedColor: AppColors.brandPrimary,
                  ),
                  enableActiveFill: true,
                  onCompleted: (value) {
                    controller.verifyOtp();
                  },
                ),
                const SizedBox(height: 32),

                // Verify Account Button
                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    child: CustomRaisedButton(
                      text: controller.isLoading.value
                          ? 'Verifying...'
                          : 'Verify Account',
                      onTap: controller.isLoading.value ? () {} : controller.verifyOtp,
                      isFilled: true,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Resend OTP Link
                Obx(
                  () => GestureDetector(
                    onTap: controller.isLoading.value ? null : controller.resendOtp,
                    child: const CustomText(
                      text: 'Resend OTP',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
