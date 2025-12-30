import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/utils/app_utils.dart';
import 'package:aavak_egs/utils/router_utils.dart';

class ProfileController extends GetxController {
  final name = 'John Deo'.obs;
  final email = 'john@gmail.com'.obs;
  final profileImage = ''.obs; // set to empty; can be updated from service

  // Example: toggle a simple completed flag
  final isCompleted = true.obs;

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
