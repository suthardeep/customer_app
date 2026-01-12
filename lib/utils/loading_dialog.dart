import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class LoadingDialog {
  LoadingDialog._();

  static bool _isShowing = false;

  /// Show a loading dialog
  ///
  /// Parameters:
  /// - [message]: Optional message to display below the spinner
  /// - [barrierDismissible]: Whether tapping outside dismisses the dialog (default: false)
  static void show({String? message, bool barrierDismissible = false}) {
    if (_isShowing) return; // Prevent multiple dialogs

    _isShowing = true;
    Get.dialog(
      PopScope(
        canPop: barrierDismissible,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 50,
                  height: 50,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandPrimary),
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black26,
    );
  }

  /// Hide the loading dialog
  static void hide() {
    if (_isShowing) {
      _isShowing = false;
      Get.back();
    }
  }

  /// Show loading, execute action, then hide
  ///
  /// Example:
  /// ```dart
  /// await LoadingDialog.showWhile(
  ///   message: 'Adding to cart...',
  ///   action: () async {
  ///     await CartApiService.instance.addToCart(...);
  ///   },
  /// );
  /// ```
  static Future<T> showWhile<T>({
    required Future<T> Function() action,
    String? message,
    bool barrierDismissible = false,
  }) async {
    try {
      show(message: message, barrierDismissible: barrierDismissible);
      final result = await action();
      return result;
    } finally {
      hide();
    }
  }

  /// Show a custom loading dialog with animation
  static void showWithAnimation({
    String? message,
    bool barrierDismissible = false,
    Widget? customLoader,
  }) {
    if (_isShowing) return;

    _isShowing = true;
    Get.dialog(
      PopScope(
        canPop: barrierDismissible,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                customLoader ??
                    const SizedBox(
                      width: 60,
                      height: 60,
                      child: CircularProgressIndicator(
                        strokeWidth: 4,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandPrimary),
                      ),
                    ),
                if (message != null) ...[
                  const SizedBox(height: 20),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black38,
    );
  }

  /// Show cart action loader (specialized for cart operations)
  static void showCartAction({required String action}) {
    show(message: '$action...');
  }
}
