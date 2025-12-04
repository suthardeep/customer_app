import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:toastification/toastification.dart';
import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/custom/custom_text.dart';

class SnackBarUtils {
  SnackBarUtils._();

  static void showSimple({
    required String title,
    String? message,
    Color? color,
    Color? textColor,
  }) {
    toastification.dismissAll();
    toastification.show(
      backgroundColor: color ?? Colors.green,
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 30),
      borderSide: BorderSide.none,
      showProgressBar: false,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: title,
            color: textColor ?? Colors.white,
          ),
          if (message != null)
            CustomText(
              text: message,
              color: textColor ?? Colors.white,
            )
        ],
      ),
      type: ToastificationType.info,
      closeButton: const ToastCloseButton(showType: CloseButtonShowType.none),
      autoCloseDuration: const Duration(seconds: 10),
      icon: const SizedBox(),
      animationBuilder: (context, animation, alignment, child) {
        var begin = const Offset(0.0, -1.0);
        var end = const Offset(0.0, 0.0);
        var tween = Tween(begin: begin, end: end);
        var offsetAnimation = animation.drive(tween);
        return SlideTransition(
          position: offsetAnimation,
          child: child,
        );
      },
    );
  }

  static void showApiSuccess({
    String? title,
    String? message,
  }) {
    if (Get.context != null) {
      toastification.dismissAll();
      toastification.show(
        backgroundColor: Colors.green,
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 30),
        borderSide: BorderSide.none,
        showProgressBar: false,
        title: CustomText(
          text: title ?? "Success",
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        description: CustomText(
          text: message ?? "",
          color: Colors.white,
        ),
        type: ToastificationType.info,
        closeButton: const ToastCloseButton(showType: CloseButtonShowType.none),
        autoCloseDuration: const Duration(seconds: 2),
        icon: const SizedBox(),
        animationBuilder: (context, animation, alignment, child) {
          var begin = const Offset(0.0, -1.0);
          var end = const Offset(0.0, 0.0);
          var tween = Tween(begin: begin, end: end);
          var offsetAnimation = animation.drive(tween);
          return SlideTransition(
            position: offsetAnimation,
            child: child,
          );
        },
      );
    }
  }

  static void showApiFailed({required ApiError error}) {
    /// If user has cancel the request
    /// dont have to show error message
    if (error.title == "Cancel Request" || Get.context == null) {
      return;
    }

    toastification.dismissAll();
    toastification.show(
      backgroundColor: Colors.red,
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 30),
      borderSide: BorderSide.none,
      showProgressBar: false,
      title: CustomText(
        text: error.title,
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
      description: CustomText(
        text: error.message,
        color: Colors.white,
      ),
      type: ToastificationType.error,
      closeButton: const ToastCloseButton(showType: CloseButtonShowType.none),
      autoCloseDuration: const Duration(seconds: 2),
      icon: const SizedBox(),
      animationBuilder: (context, animation, alignment, child) {
        var begin = const Offset(0.0, -1.0);
        var end = const Offset(0.0, 0.0);
        var tween = Tween(begin: begin, end: end);
        var offsetAnimation = animation.drive(tween);
        return SlideTransition(
          position: offsetAnimation,
          child: child,
        );
      },
    );
  }
}

