import 'package:aavak_egs/models/user_model.dart';
import 'package:aavak_egs/modules/explore/explore_screen.dart';
import 'package:aavak_egs/modules/home/home_screen.dart';
import 'package:aavak_egs/modules/profile/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/services/aavak_api_service.dart';
import 'package:aavak_egs/services/deep_link_service.dart';
import 'package:aavak_egs/services/data_processing_service.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:aavak_egs/utils/app_utils.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/models/profile_response.dart';

class DashboardController extends GetxController {
  final phoneNumber = ''.obs;
  final profile = Rxn<ProfileResponse>();
  final isLoading = false.obs;
  final responseFromInvest = ''.obs;
  final DeepLinkService _deepLinkService = DeepLinkService();
  Rx<int> currentIndex = 0.obs;
  Rx<UserModel> currentUser = AppUtils.userDetails;

  @override
  void onInit() {
    super.onInit();
    _initDeepLinks();
    _loadUserData();

    AppUtils.userDetails.listen((user) {
      currentUser.value = user;
    });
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

  Widget getChild() {
    switch (currentIndex.value) {
      case 0:
        return const HomeScreen();
      case 1:
        return const ExploreScreen();
      case 2:
        return SizedBox(
          height: Get.height,
          width: Get.width,
        ); // Placeholder for Cart Screen
      case 3:
        return const ProfileScreen(); // Placeholder for Profile Screen
      default:
        return const HomeScreen();
    }
  }

  Future<void> _loadUserData() async {
    phoneNumber.value = await AuthService.getPhoneNumber() ?? '';
    await _loadProfileSummary();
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
      final response = await AavakEgsApiService.getProfile();

      if (response.status == ApiStatus.success && response.data != null) {
        try {
          profile.value = ProfileResponse.fromJson(response.data as Map<String, dynamic>);
          await _loadProfileSummary();
        } catch (e) {
          SnackBarUtils.showApiFailed(
            error: ApiError(title: 'Error', message: 'Failed to parse profile'),
          );
        }
      }
    } catch (e) {
      SnackBarUtils.showApiFailed(
        error: ApiError(title: 'Error', message: 'Failed to load profile'),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadProfileSummary() async {
    try {
      currentUser.value = AppUtils.userDetails.value;
    } catch (_) {}
  }

  Future<void> refreshUserSummary() => _loadProfileSummary();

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
