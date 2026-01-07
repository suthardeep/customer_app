import 'dart:io';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/models/user_model.dart';
import 'package:aavak_egs/modules/dashboard/dashboard_controller.dart';
import 'package:aavak_egs/modules/profile/profile_controller.dart';
import 'package:aavak_egs/services/aavak_api_service.dart';
import 'package:aavak_egs/services/media_service.dart';
import 'package:aavak_egs/services/storage_service/storage.dart';
import 'package:aavak_egs/utils/app_utils.dart';
import 'package:aavak_egs/utils/logs_utils.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class ProfileEditController extends GetxController {
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final mobileController = TextEditingController();
  final dobController = TextEditingController();
  final passwordController = TextEditingController();

  final selectedImageFile = Rx<File?>(null);
  final profileImageUrl = ''.obs;
  final isLoading = false.obs;
  final isSaving = false.obs;

  DateTime? _selectedDob;

  late UserModel currentUser;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      isLoading.value = true;
      final user = await Storage.instance.getUser();
      if (user != null) {
        currentUser = user;
        fullNameController.text = user.name;
        emailController.text = user.email;
        mobileController.text = user.mobile;
        if ((user.dateOfBirth ?? '').isNotEmpty) {
          final parsed = DateTime.tryParse(user.dateOfBirth!);
          if (parsed != null) {
            _selectedDob = parsed;
            dobController.text = DateFormat('dd/MM/yyyy').format(parsed);
          } else {
            dobController.text = user.dateOfBirth ?? '';
          }
        }
        profileImageUrl.value = user.profileImageUrl ?? '';
      }
    } catch (e) {
      LogsUtils.error('Error loading user data: $e', name: 'ProfileEditController');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        selectedImageFile.value = File(pickedFile.path);
      }
    } catch (e) {
      LogsUtils.error('Error picking image: $e', name: 'ProfileEditController');
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Failed to pick image',
        color: Colors.red,
      );
    }
  }

  Future<void> saveProfile() async {
    try {
      isSaving.value = true;

      String? uploadedImageUrl = profileImageUrl.value;

      // Step 1: Upload image if selected
      if (selectedImageFile.value != null) {
        LogsUtils.info('Uploading profile image...', name: 'ProfileEditController');
        uploadedImageUrl = await MediaService.instance.uploadImage(
          imageFile: selectedImageFile.value!,
          group: 'profilePhoto',
          uploader: 'customer',
          platformType: 'customer',
          type: 'image',
        );

        if (uploadedImageUrl == null) {
          SnackBarUtils.showSimple(
            title: 'Error',
            message: 'Failed to upload image',
            color: Colors.red,
          );
          isSaving.value = false;
          return;
        }
      }

      // Step 2: Update profile with new data
      LogsUtils.info('Updating profile...', name: 'ProfileEditController');

      final updateData = {
        'fullName': fullNameController.text.trim(),
        if (emailController.text.trim().isNotEmpty) 'email': emailController.text.trim(),
        if (uploadedImageUrl.isNotEmpty) 'profileImageUrl': uploadedImageUrl,
        if (_selectedDob != null) 'dateOfBirth': _selectedDob!.toIso8601String(),
      };

      final response = await AavakEgsApiService.updateProfile(updateData);

      if (response.status == ApiStatus.success) {
        await Get.find<ProfileController>().fetchProfileData();
        await AppUtils.updateUser();
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().refreshUserSummary();
        }

        SnackBarUtils.showApiSuccess(
          title: 'Success',
          message: 'Profile updated successfully',
        );
        // Navigate back to profile screen
        Get.back();
      } else {
        SnackBarUtils.showSimple(
          title: 'Error',
          message: 'Failed to update profile',
          color: Colors.red,
        );
      }
    } catch (e) {
      LogsUtils.error('Error saving profile: $e', name: 'ProfileEditController');
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'An error occurred while saving profile',
        color: Colors.red,
      );
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    fullNameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    dobController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void setDob(DateTime date) {
    _selectedDob = date;
    dobController.text = DateFormat('dd/MM/yyyy').format(date);
  }
}
