import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/app1_api_service.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/services/deep_link_service.dart';
import 'package:aavak_egs/utils/app_utils.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class OtpController extends GetxController {
  final otpController = TextEditingController();
  final phoneNumber = ''.obs;
  final isLoading = false.obs;
  final DeepLinkService _deepLinkService = DeepLinkService();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is String) {
      phoneNumber.value = args;
    }
  }

  Future<void> verifyOtp() async {
    if (otpController.text.isEmpty || otpController.text.length != 6) {
      SnackBarUtils.showApiFailed(
        error: ApiError(title: 'Error', message: 'Please enter a valid 6-digit OTP'),
      );
      return;
    }

    isLoading.value = true;

    try {
      final response = await App1ApiService.verifyOtp(
        phone: phoneNumber.value,
        otp: otpController.text,
      );

      if (response.isSuccess && response.data != null) {
        await AuthService.saveTokens(
          accessToken: response.data!.accessToken,
          refreshToken: response.data!.refreshToken,
          hashToken: response.data!.hashToken,
        );
        await AuthService.setLoggedIn(phoneNumber.value);

        // Refresh login status in AppUtils
        await AppUtils.refreshLoginStatus();

        // Check if there's a pending login request from App 2
        final hasPendingRequest = await AuthService.hasPendingLoginRequest();
        if (hasPendingRequest) {
          await _sendTokenToApp2(response.data!.hashToken);
          await AuthService.setPendingLoginRequest(false);
        }

        Get.offAllNamed(RouterUtils.dashboard);
      } else {
        SnackBarUtils.showApiFailed(
          error: ApiError(title: 'Error', message: response.message ?? 'Invalid OTP'),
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

  Future<void> _sendTokenToApp2(String hashToken) async {
    try {
      final success = await _deepLinkService.launchApp2({
        'action': 'login_success',
        'hashToken': hashToken,
      });

      if (success) {
        SnackBarUtils.showSimple(
          title: 'Success',
          message: 'Login credentials shared with Aavak Finance',
          color: AppColors.success,
        );
      }
    } catch (e) {
      print('Error sending token to App 2: $e');
    }
  }

  @override
  void onClose() {
    super.onClose();
    otpController.dispose();
  }
}
