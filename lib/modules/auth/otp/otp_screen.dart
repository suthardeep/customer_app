import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:aavak_egs/modules/auth/otp/otp_controller.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/custom/custom_text.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OtpController());

    return Scaffold(
      appBar: AppBar(
        title: const CustomText(text: 'Verify OTP'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CustomText(
                text: 'Enter the OTP sent to',
                fontSize: 16,
              ),
              const SizedBox(height: 8),
              Obx(
                () => CustomText(
                  text: controller.phoneNumber.value,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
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
                  activeColor: AppColors.primary,
                  inactiveColor: Colors.grey,
                  selectedColor: AppColors.primary,
                ),
                enableActiveFill: true,
                onCompleted: (value) {
                  controller.verifyOtp();
                },
              ),
              const SizedBox(height: 24),

              // Verify Button
              Obx(
                () => CustomRaisedButton(
                  text: controller.isLoading.value ? 'Verifying...' : 'Verify OTP',
                  onTap: controller.isLoading.value ? () {} : controller.verifyOtp,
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

