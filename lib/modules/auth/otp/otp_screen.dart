import 'package:aavak_egs/utils/extension.dart';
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
    final maskLength = phone.length - countryCode.length - 3;
    final masked = maskLength > 0 ? ''.padLeft(maskLength, 'X') : '';
    return '$countryCode$masked$lastThree';
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OtpController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: SizedBox(
          height: Get.height,
          child: Column(
            children: [
              // Top hero image similar to login screen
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
                      // 24.g,
                      // // Logo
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
                      // Verify OTP heading
                      const CustomText(
                        text: 'Verify OTP',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff008CBF),
                      ),
                      24.g,

                      // Instruction text
                      Obx(
                        () => CustomText(
                          text:
                              "We've sent you a 6-digit verification code to your\nmobile number ${_maskPhoneNumber(controller.phoneNumber.value)}",
                          fontSize: 14,
                          color: Colors.black87,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      24.g,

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
                      24.g,

                      // Verify Account Button
                      Obx(
                        () => CustomRaisedButton(
                          text: controller.isLoading.value
                              ? 'Verifying...'
                              : 'Verify Account',
                          onTap: controller.isLoading.value
                              ? () {}
                              : controller.verifyOtp,
                          width: double.infinity,
                          bgColor: AppColors.brandPrimary,
                          textColor: Colors.white,
                          border: 10,
                        ),
                      ),
                      18.g,

                      // Resend OTP Link
                      Obx(
                        () => GestureDetector(
                          onTap: controller.isLoading.value ? null : controller.resendOtp,
                          child: const CustomText(
                            text: 'Resend OTP',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.brandPrimary,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      20.g,
                    ],
                  ),
                ),
              ),
              20.g,
            ],
          ),
        ),
      ),
    ); // end Scaffold
  }
}
