import 'package:flutter/material.dart';
import 'package:aavak_egs/custom/custom_text.dart';
import 'package:aavak_egs/theme/app_colors.dart';

// ignore: must_be_immutable
class CustomRaisedButton extends StatelessWidget {
  VoidCallback onTap;
  double? width;
  double? height;
  double? marginDouble;
  double? border;
  Widget? child;
  String? text;
  double? padding = 12.0;
  Color? bgColor;
  Color? bgBorderColor;
  Color? textColor;
  Alignment? textAlignment;
  bool isFilled;

  CustomRaisedButton({
    super.key,
    this.child,
    this.text,
    this.width,
    this.height,
    this.border = 12.0,
    this.marginDouble = 0.0,
    this.bgBorderColor,
    this.padding,
    required this.onTap,
    this.bgColor,
    this.textAlignment,
    this.textColor,
    this.isFilled = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color resolvedBackgroundColor =
        bgColor ?? (isFilled ? AppColors.primary : Colors.transparent);
    final Color? resolvedBorderColor =
        bgBorderColor ?? (isFilled ? null : Colors.white);
    final Color resolvedTextColor =
        textColor ?? (isFilled ? Colors.white : Colors.white);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: marginDouble!),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.all(0.0),
          backgroundColor: resolvedBackgroundColor,
          elevation: 0,
          splashFactory: NoSplash.splashFactory,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(border!),
          ),
        ),
        onPressed: onTap,
        child: Container(
          width: width,
          alignment: textAlignment ?? Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(
              Radius.circular(resolvedBorderColor == null ? 0 : border!),
            ),
            border: Border.all(
              color: resolvedBorderColor ?? Colors.transparent,
              width: resolvedBorderColor == null ? 0 : 1,
            ),
          ),
          padding: EdgeInsets.all(padding ?? 12),
          child:
              child ??
              CustomText(
                text: text ?? "",
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: resolvedTextColor,
              ),
        ),
      ),
    );
  }
}
