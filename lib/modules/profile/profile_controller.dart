import 'package:aavak_egs/api/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/services/aavak_api_service.dart';
import 'package:aavak_egs/services/storage_service/storage.dart';
import 'package:aavak_egs/models/user_model.dart';
import 'package:aavak_egs/utils/app_utils.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/utils/logs_utils.dart';

class ProfileController extends GetxController {
  final name = ''.obs;
  final email = ''.obs;
  final mobile = ''.obs;
  final profileImage = ''.obs;
  final isLoading = false.obs;

  // Example: toggle a simple completed flag
  final isCompleted = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      isLoading.value = true;

      // First, load from local storage
      final cachedUser = await Storage.instance.getUser();
      if (cachedUser != null) {
        _updateUserFields(cachedUser);
      }

      // Then fetch fresh data from API
      await fetchProfileData();
    } catch (e) {
      LogsUtils.error('Error loading user data: $e', name: 'ProfileController');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchProfileData() async {
    try {
      final response = await AavakEgsApiService.getProfile();

      if (response.status == ApiStatus.success && response.data != null) {
        // Parse user data from API response
        final userData = response.data['data'] ?? response.data;
        final user = UserModel.fromApiUser(userData);

        // Save to storage
        await Storage.instance.saveUser(user);

        // Update UI
        _updateUserFields(user);
      }
    } catch (e) {
      LogsUtils.error('Error fetching profile data: $e', name: 'ProfileController');
    }
  }

  void _updateUserFields(UserModel user) {
    name.value = user.name;
    email.value = user.email;
    mobile.value = user.mobile;
    profileImage.value = user.profileImageUrl ?? '';
    // Set isCompleted based on whether user has all required fields
    isCompleted.value = user.name.isNotEmpty && user.email.isNotEmpty;
  }

  void updateName(String v) => name.value = v;
  void updateEmail(String v) => email.value = v;

  Future<void> logout() async {
    final shouldLogout = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Logout'),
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
}
