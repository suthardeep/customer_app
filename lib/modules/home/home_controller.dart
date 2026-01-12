import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/services/aavak_api_service.dart';
import 'package:aavak_egs/services/deep_link_service.dart';
import 'package:aavak_egs/services/data_processing_service.dart';
import 'package:aavak_egs/services/cart_service.dart';
import 'package:aavak_egs/services/api/address_api_service.dart';
import 'package:aavak_egs/utils/app_utils.dart';
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/models/profile_response.dart';
import 'package:aavak_egs/models/address_model.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/widgets/location_bottom_sheet.dart';

class HomeController extends GetxController {
  final phoneNumber = ''.obs;
  final profile = Rxn<ProfileResponse>();
  final isLoading = false.obs;
  final responseFromInvest = ''.obs;
  final selectedCategoryIndex = 0.obs;
  final DeepLinkService _deepLinkService = DeepLinkService();
  // Addresses loaded from API
  final addresses = <AddressModel>[].obs;
  final isLoadingAddresses = false.obs;

  final selectedAddressIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _initDeepLinks();
    _loadUserData();
    _syncCart();
    _loadAddresses();
  }

  /// Sync cart with server on app start
  Future<void> _syncCart() async {
    try {
      await CartService.instance.syncWithServer();
    } catch (e) {
      // Silently fail - cart sync is not critical for app startup
      print('Failed to sync cart on startup: $e');
    }
  }

  void selectCategory(int index) {
    selectedCategoryIndex.value = index;
  }

  void selectAddress(int index) {
    selectedAddressIndex.value = index;
  }

  void openLocationBottomSheet() {
    Get.bottomSheet(
      const LocationBottomSheet(),
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
    );
  }

  /// Load addresses from API
  Future<void> _loadAddresses() async {
    try {
      isLoadingAddresses.value = true;

      final response = await AddressApiService.instance.getAddresses();

      if (response.status == ApiStatus.success) {
        addresses.value = response.data;
        // Select default address if available, otherwise select first
        final defaultIndex = addresses.indexWhere((a) => a.isDefault);
        if (defaultIndex != -1) {
          selectedAddressIndex.value = defaultIndex;
        } else if (addresses.isNotEmpty) {
          selectedAddressIndex.value = 0;
        }
      } else {
        // Silently fail - addresses are not critical for app startup
        print('Failed to load addresses: ${response.message}');
      }
    } catch (e) {
      // Silently fail - addresses are not critical for app startup
      print('Error loading addresses: $e');
    } finally {
      isLoadingAddresses.value = false;
    }
  }

  /// Refresh addresses from API
  Future<void> refreshAddresses() async {
    await _loadAddresses();
  }

  /// Get the currently selected address
  AddressModel? get selectedAddress {
    if (addresses.isEmpty) return null;
    final index = selectedAddressIndex.value;
    if (index >= 0 && index < addresses.length) {
      return addresses[index];
    }
    return addresses.isNotEmpty ? addresses.first : null;
  }

  /// Get default address
  AddressModel? get defaultAddress {
    try {
      return addresses.firstWhere((a) => a.isDefault);
    } catch (e) {
      return addresses.isNotEmpty ? addresses.first : null;
    }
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
      final response = await AavakEgsApiService.getProfile();

      if (response.status == ApiStatus.success && response.data != null) {
        try {
          profile.value = ProfileResponse.fromJson(response.data as Map<String, dynamic>);
        } catch (e) {
          SnackBarUtils.showApiFailed(
            error: ApiError(title: 'Error', message: 'Failed to parse profile'),
          );
        }
      } else {
        SnackBarUtils.showApiFailed(
          error: ApiError(
            title: 'Error',
            message: response.message.isNotEmpty
                ? response.message
                : 'Failed to load profile',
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
            child: const Text('Cancel', style: TextStyle(color: AppColors.black)),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Logout', style: TextStyle(color: AppColors.black)),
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
