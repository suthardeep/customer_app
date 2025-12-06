import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/app1_api_service.dart';
import 'package:aavak_egs/services/deep_link_service.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class LoginController extends GetxController {
  final phoneController = TextEditingController();
  final isLoading = false.obs;
  final DeepLinkService _deepLinkService = DeepLinkService();

  @override
  void onInit() {
    super.onInit();
    _initDeepLinks();
  }

  void _initDeepLinks() {
    _deepLinkService.initDeepLinks();
    _deepLinkService.onDeepLinkReceived = (Map<String, String> params) {
      _handleDeepLinkResponse(params);
    };
  }

  void _handleDeepLinkResponse(Map<String, String> params) {
    try {
      if (params.containsKey('action') && params['action'] == 'request_login') {
        AuthService.setPendingLoginRequest(true);
        SnackBarUtils.showSimple(
          title: 'Login Request',
          message: 'Aavak Finance requested login. Please login to share credentials.',
          color: AppColors.info,
        );
        _deepLinkService.clearDeepLinkState();
      } else {
        _deepLinkService.clearDeepLinkState();
      }
    } catch (e) {
      _deepLinkService.clearDeepLinkState();
      print('Error handling deep link: $e');
    }
  }

  Future<void> sendOtp() async {
    if (phoneController.text.isEmpty) {
      SnackBarUtils.showApiFailed(
        error: ApiError(title: 'Error', message: 'Please enter phone number'),
      );
      return;
    }

    isLoading.value = true;

    try {
      final response = await App1ApiService.sendOtp(phoneController.text);

      if (response.isSuccess) {
        Get.toNamed(RouterUtils.otp, arguments: phoneController.text);
      } else {
        SnackBarUtils.showApiFailed(
          error: ApiError(title: 'Error', message: response.message ?? 'Failed to send OTP'),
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

