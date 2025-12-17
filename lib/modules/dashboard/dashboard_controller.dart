import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/services/aavak_api_service.dart';
import 'package:aavak_egs/services/deep_link_service.dart';
import 'package:aavak_egs/services/data_processing_service.dart';
import 'package:aavak_egs/utils/app_utils.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/models/profile_response.dart';

class DashboardController extends GetxController {
  final phoneNumber = ''.obs;
  final profile = Rxn<ProfileResponse>();
  final isLoading = false.obs;
  final responseFromInvest = ''.obs;
  final DeepLinkService _deepLinkService = DeepLinkService();
  Rx<int> currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _initDeepLinks();
    _loadUserData();
  }

  void _initDeepLinks() {
    _deepLinkService.initDeepLinks();

    _deepLinkService.onResponseReceived = (String response) {
      responseFromInvest.value = response;
      _showResponseDialog(response);
    };

    _deepLinkService.onDataReceived = (String data) {
      _processDataFromInvest(data);
    };

    _deepLinkService.onNavigateToLogin = () {
      Get.offAllNamed(RouterUtils.login);
    };
  }

  Future<void> _loadUserData() async {
    phoneNumber.value = await AuthService.getPhoneNumber() ?? '';
    await loadProfile();
  }

  Future<void> loadProfile() async {
    final accessToken = await AuthService.getAccessToken();
    if (accessToken == null) {
      Get.offAllNamed(RouterUtils.login);
      return;
    }

    isLoading.value = true;

    try {
      final response = await AavakEgsApiService.getProfile(accessToken);

      if (response.isSuccess && response.data != null) {
        profile.value = response.data;
      } else {
        SnackBarUtils.showApiFailed(
          error: ApiError(
            title: 'Error',
            message: response.message ?? 'Failed to load profile',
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

  Future<void> logout() async {
    final shouldLogout = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel', style: TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Logout', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await AuthService.logout();
      await AppUtils.refreshLoginStatus();
      Get.offAllNamed(RouterUtils.login);
    }
  }

  Future<void> _processDataFromInvest(String data) async {
    final shouldProcess = await _showDataReceivedDialog(data);

    if (shouldProcess) {
      final token = await DataProcessingService.processDataFromInvest(data);
      await _deepLinkService.launchInvest({'token': token, 'response': token});
    }
  }

  Future<bool> _showDataReceivedDialog(String data) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Data Received'),
        content: Text('Process data: $data?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Process'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showResponseDialog(String response) {
    Get.dialog(
      AlertDialog(
        title: const Text('Response from Invest'),
        content: Text(response),
        actions: [TextButton(onPressed: () => Get.back(), child: const Text('OK'))],
      ),
    );

    if (!DataProcessingService.testMode) {
      DataProcessingService.processFinalApiCall(response);
    }
  }

  Future<void> sendDataToInvest() async {
    await _deepLinkService.sendDataToInvest('Data from Aavak Retail');
  }

  @override
  void onClose() {
    _deepLinkService.dispose();
    super.onClose();
  }
}
