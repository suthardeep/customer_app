import 'package:flutter/material.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:toastification/toastification.dart';
import 'package:aavak_egs/custom/custom_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:aavak_egs/utils/extension.dart';

class ToastUtils {
  ToastUtils._();

  static late ToastificationItem _currentToast;

  static void showNotificationToast({
    String? icon,
    String? title,
    required String message,
    VoidCallback? onTap,
  }) {
    try {
      toastification.dismiss(_currentToast);
    } catch (e) {
      debugPrint(e.toString());
    }

    _currentToast = toastification.showCustom(
      autoCloseDuration: const Duration(seconds: 4),
      alignment: Alignment.topRight,
      dismissDirection: DismissDirection.vertical,
      callbacks: ToastificationCallbacks(
        onAutoCompleteCompleted: (v) {
          v.stop();
        },
        onCloseButtonTap: (v) {},
        onDismissed: (v) {},
        onTap: onTap == null
            ? null
            : (v) {
                onTap();
                v.stop();
              },
      ),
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
      builder: (BuildContext context, ToastificationItem holder) {
        return GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(top: 0, left: 16, right: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: context.primaryColor,
              border: Border.all(
                color: Colors.white.withAlphaOpacity(0.08),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: icon,
                      height: 40,
                      width: 40,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      errorWidget: (context, url, error) => const Icon(
                        Icons.image,
                        size: 20,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  10.g,
                ],
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      3.g,
                      if (title != null)
                        Row(
                          children: [
                            Expanded(
                              child: CustomText(
                                text: title,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xff111111),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      CustomText(
                        text: message,
                        overflow: TextOverflow.clip,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xff111111),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

