import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/aavak_api_service.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/api/enums.dart';

class SignupController extends GetxController {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final isLoading = false.obs;
  final isTermsAccepted = false.obs;

  Future<void> createAccount() async {
    if (nameController.text.isEmpty) {
      SnackBarUtils.showApiFailed(
        error: ApiError(title: 'Error', message: 'Please enter your full name'),
      );
      return;
    }

    if (phoneController.text.isEmpty) {
      SnackBarUtils.showApiFailed(
        error: ApiError(title: 'Error', message: 'Please enter phone number'),
      );
      return;
    }

    if (!isTermsAccepted.value) {
      SnackBarUtils.showApiFailed(
        error: ApiError(
          title: 'Error',
          message: 'Please accept the terms and conditions',
        ),
      );
      return;
    }

    isLoading.value = true;

    try {
      // Call API to create account and send OTP
      final response = await AavakEgsApiService.sendOtp(phoneController.text,true);

      if (response.status == ApiStatus.success) {
        // Navigate to OTP screen with phone number and name
        Get.toNamed(
          RouterUtils.otp,
          arguments: {
            'phone': phoneController.text,
            'name': nameController.text.trim(),
            'isSignup': true,
          },
        );
      } else {
        SnackBarUtils.showApiFailed(
          error: ApiError(
            title: 'Error',
            message: response.message.isNotEmpty
                ? response.message
                : 'Failed to send OTP',
          ),
        );
      }
    } catch (e) {
      SnackBarUtils.showApiFailed(
        error: ApiError(title: 'Error', message: 'Error: $e'),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void navigateToLogin() {
    Get.offAllNamed(RouterUtils.login);
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    super.onClose();
  }
}
