// lib/theme/theme_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/services/storage_service/storage.dart';

class ThemeController extends GetxController {
  Storage storage = Storage.instance;
  final _key = 'isDarkMode';

  var isDarkMode = false.obs;

  @override
  void onInit() async {
    super.onInit();
    // Load saved theme preference
    final savedTheme = await storage.read(key: _key);
    isDarkMode.value = savedTheme == 'true';
    // Or set default theme
    // isDarkMode.value = true; // Default to dark mode
  }

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    storage.write(key: _key, value: isDarkMode.value.toString());
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  ThemeMode get themeMode => isDarkMode.value ? ThemeMode.dark : ThemeMode.light;
}

