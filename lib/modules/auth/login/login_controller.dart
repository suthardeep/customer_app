import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/aavak_api_service.dart';
import 'package:aavak_egs/services/deep_link_service.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:aavak_egs/api/api_error.dart';

class LoginController extends GetxController {
  final phoneController = TextEditingController();
  final isLoading = false.obs;
  final isTermsAccepted = false.obs;
  final DeepLinkService _deepLinkService = DeepLinkService();

  @override
  void onInit() {
    super.onInit();
    _initDeepLinks();
  }

  void _initDeepLinks() {
    // Deep link handling is centralized in DeepLinkService
    // Just ensure it's initialized
    _deepLinkService.initDeepLinks();

    // Set navigation callback if needed
    _deepLinkService.onNavigateToLogin = () {
      // Already on login screen, no need to navigate
    };
  }

  void navigateToSignUp() {
    Get.toNamed(RouterUtils.signup);
  }

  Future<void> sendOtp() async {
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
      final response = await AavakEgsApiService.sendOtp(phoneController.text);

      if (response.isSuccess) {
        Get.toNamed(RouterUtils.otp, arguments: phoneController.text);
      } else {
        SnackBarUtils.showApiFailed(
          error: ApiError(
            title: 'Error',
            message: response.message ?? 'Failed to send OTP',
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

  @override
  void onClose() {
    phoneController.dispose();
    _deepLinkService.dispose();
    super.onClose();
  }
}
