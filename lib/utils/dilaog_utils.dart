import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class DialogUtils {
  static bool _showProgress = false;
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static void showProgress() {
    if (!_showProgress) {
      _showProgress = true;
      Get.dialog(
        const ProgressDialog(),
        barrierDismissible: false,
        navigatorKey: navigatorKey,
      );
    }
  }

  static void showSuccessDialog(String title) {
    Get.dialog(
      AlertDialog(
        title: Text(title),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  static void dismissProgress() {
    if (_showProgress) {
      _showProgress = false;
      navigatorKey.currentState?.pop();
    }
  }
}

class ProgressDialog extends StatelessWidget {
  const ProgressDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: SizedBox(
          height: Get.height,
          width: Get.width,
          child: Stack(
            children: [
              Center(
                child: SizedBox(
                  height: 150,
                  width: 150,
                  child: CircularProgressIndicator(
                    strokeCap: StrokeCap.butt,
                    strokeWidth: 15,
                    backgroundColor: context.primaryColor.withAlphaOpacity(0.04),
                    valueColor: AlwaysStoppedAnimation(context.primaryColor),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

