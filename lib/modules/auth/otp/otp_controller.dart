import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/aavak_api_service.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/services/deep_link_service.dart';
import 'package:aavak_egs/services/app_detector_service.dart';
import 'package:aavak_egs/utils/app_utils.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class OtpController extends GetxController {
  final otpController = TextEditingController();
  final phoneNumber = ''.obs;
  final userName = ''.obs;
  final isSignup = false.obs;
  final isLoading = false.obs;
  final DeepLinkService _deepLinkService = DeepLinkService();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is String) {
      phoneNumber.value = args;
    } else if (args is Map) {
      phoneNumber.value = args['phone'] ?? '';
      userName.value = args['name'] ?? '';
      isSignup.value = args['isSignup'] ?? false;
    }
  }

  Future<void> resendOtp() async {
    if (phoneNumber.value.isEmpty) {
      SnackBarUtils.showApiFailed(
        error: ApiError(title: 'Error', message: 'Phone number not found'),
      );
      return;
    }

    isLoading.value = true;

    try {
      final response = await AavakEgsApiService.sendOtp(phoneNumber.value);

      if (response.status == ApiStatus.success) {
        SnackBarUtils.showSimple(
          title: 'Success',
          message: 'OTP sent successfully',
          color: AppColors.success,
        );
      } else {
        SnackBarUtils.showApiFailed(
          error: ApiError(
            title: 'Error',
            message: response.message.isNotEmpty
                ? response.message
                : 'Failed to resend OTP',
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

  Future<void> verifyOtp() async {
    if (otpController.text.isEmpty || otpController.text.length != 6) {
      SnackBarUtils.showApiFailed(
        error: ApiError(title: 'Error', message: 'Please enter a valid 6-digit OTP'),
      );
      return;
    }

    isLoading.value = true;

    try {
      final response = await AavakEgsApiService.verifyOtp(
        phone: phoneNumber.value,
        otp: otpController.text,
        name: userName.value,
      );
      if (response.status == ApiStatus.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final access = (data['accessToken'] ?? data['access_token']) as String? ?? '';
        final refresh = (data['refreshToken'] ?? data['refresh_token']) as String? ?? '';
        final hash =
            (data['hashToken'] ??
                    data['hash_token'] ??
                    data['user']?['hashToken'] ??
                    data['user']?['hash_token'])
                as String? ??
            '';
        await AuthService.saveTokens(
          accessToken: access,
          refreshToken: refresh,
          hashToken: hash,
        );
        await AuthService.setLoggedIn(phoneNumber.value);

        // Refresh login status in AppUtils
        await AppUtils.refreshLoginStatus();

        // Check if there's a pending login request from invest app
        final hasPendingRequest = await AuthService.hasPendingLoginRequest();
        if (hasPendingRequest) {
          // Clear the pending flag first
          await AuthService.setPendingLoginRequest(false);

          // Refresh token before sending (as per documentation)
          print('Refreshing token before sending hashToken to invest...');
          final tokenRefreshed = await AavakEgsApiService.refreshTokenIfNeeded();
          if (!tokenRefreshed) {
            print('⚠️ Failed to refresh token, using stored hashToken');
          } else {
            print('✅ Token refreshed successfully');
          }

          // Get hashToken (may have been updated by refresh)
          final hashToken = await AuthService.getHashToken();

          if (hashToken != null && hashToken.isNotEmpty) {
            await _sendTokenToApp2(hashToken);
            // Don't navigate - Invest will open (as per documentation)
            return;
          } else {
            SnackBarUtils.showApiFailed(
              error: ApiError(
                title: 'Error',
                message: 'No hash token available. Please login again.',
              ),
            );
          }
        }

        await AppUtils.updateUser();

        // Normal login flow - navigate to home screen
        Get.offAllNamed(RouterUtils.dashboard);
      } else {
        SnackBarUtils.showApiFailed(
          error: ApiError(
            title: 'Error',
            message: response.error.message.isNotEmpty
                ? response.error.message
                : 'Invalid OTP',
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

  Future<void> _sendTokenToApp2(String hashToken) async {
    try {
      // Check if Invest is installed
      final isInvestInstalled = await AppDetectorService.isInvestInstalled();
      if (!isInvestInstalled) {
        SnackBarUtils.showApiFailed(
          error: ApiError(title: 'Error', message: 'Aavak Invest is not installed'),
        );
        // Navigate to home if Invest is not installed
        Get.offAllNamed(RouterUtils.dashboard);
        return;
      }

      // Prepare data to send
      final data = {
        'hashToken': hashToken,
        'sourceApp': 'aavak-retail',
        'targetApp': 'aavak-invest',
        'from_app': 'egs',
      };

      // Use Universal Link for sending tokens (more reliable as per documentation)
      final success = await _deepLinkService.launchInvest(data, useAppLink: true);

      if (success) {
        SnackBarUtils.showSimple(
          title: 'Success',
          message: 'Login credentials sent to Aavak Invest. Opening Aavak Invest...',
          color: AppColors.success,
        );
        // Don't navigate - Invest will open (as per documentation)
      } else {
        // If failed to launch, navigate to home
        SnackBarUtils.showApiFailed(
          error: ApiError(title: 'Error', message: 'Failed to launch Invest app'),
        );
        Get.offAllNamed(RouterUtils.dashboard);
      }
    } catch (e) {
      print('Error sending token to Invest: $e');
      SnackBarUtils.showApiFailed(
        error: ApiError(title: 'Error', message: 'Error: $e'),
      );
      // Navigate to home on error
      Get.offAllNamed(RouterUtils.dashboard);
    }
  }
}
