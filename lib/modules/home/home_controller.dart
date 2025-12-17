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

class HomeController extends GetxController {
  final phoneNumber = ''.obs;
  final profile = Rxn<ProfileResponse>();
  final isLoading = false.obs;
  final responseFromInvest = ''.obs;
  final selectedCategoryIndex = 0.obs;
  final DeepLinkService _deepLinkService = DeepLinkService();

  @override
  void onInit() {
    super.onInit();
    _initDeepLinks();
    _loadUserData();
  }

  void selectCategory(int index) {
    selectedCategoryIndex.value = index;
  }

  void _initDeepLinks() {
    // Deep link handling is centralized in DeepLinkService
    _deepLinkService.initDeepLinks();

    // Set callbacks for UI updates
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
    // Show confirmation dialog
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
      // Refresh login status in AppUtils
      await AppUtils.refreshLoginStatus();
      Get.offAllNamed(RouterUtils.login);
    }
  }

  // Process data received from Invest (called via callback)
  Future<void> _processDataFromInvest(String data) async {
    // Show dialog to confirm processing
    final shouldProcess = await _showDataReceivedDialog(data);

    if (shouldProcess) {
      // Process data
      final token = await DataProcessingService.processDataFromInvest(data);

      // Send response back to Invest via deep link
      await _deepLinkService.launchInvest({'token': token, 'response': token});
    }
  }

  // Show dialog for data received
  Future<bool> _showDataReceivedDialog(String data) async {
    // In GetX, we'll use Get.dialog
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

  // Show response dialog
  void _showResponseDialog(String response) {
    Get.dialog(
      AlertDialog(
        title: const Text('Response from Invest'),
        content: Text(response),
        actions: [TextButton(onPressed: () => Get.back(), child: const Text('OK'))],
      ),
    );

    // Call final API if not in test mode
    if (!DataProcessingService.testMode) {
      DataProcessingService.processFinalApiCall(response);
    }
  }

  // Send data to Invest app
  Future<void> sendDataToInvest() async {
    await _deepLinkService.sendDataToInvest('Data from Aavak Retail');
  }

  @override
  void onClose() {
    _deepLinkService.dispose();
    super.onClose();
  }
}
