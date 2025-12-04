import 'package:get/get.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/services/app1_api_service.dart';
import 'package:aavak_egs/utils/app_utils.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/models/profile_response.dart';

class HomeController extends GetxController {
  final phoneNumber = ''.obs;
  final profile = Rxn<ProfileResponse>();
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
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
      final response = await App1ApiService.getProfile(accessToken);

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
    await AuthService.logout();
    // Refresh login status in AppUtils
    await AppUtils.refreshLoginStatus();
    Get.offAllNamed(RouterUtils.login);
  }
}
