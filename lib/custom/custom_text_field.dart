import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class CustomTextField extends StatefulWidget {
  final String? label;
  final TextEditingController? textEditingController;
  final TextInputType? keyboardType;
  final Color? textColor;
  final TextInputAction? action;
  final double? fontSize;
  final String? fontFamily;
  final int? maxLines;
  final FocusNode? focusNode;
  final bool? isEnabled;
  final TextAlign? textAlign;
  final Function? onEditingComplete;
  final Function(String)? onChanged;
  final IconData? prefixIcon;
  final Widget? prefixWidget;
  final Widget? suffixIcon;
  final bool isFilled;
  final Color? fillColor;
  final Color? borderColor;
  final double? borderRadius;
  final BoxDecoration? labelDecoration;
  final String? hintText;
  const CustomTextField({
    super.key,
    required this.label,
    required this.textEditingController,
    this.keyboardType,
    this.textColor,
    this.isEnabled = true,
    this.action = TextInputAction.next,
    this.fontSize,
    this.focusNode,
    this.fontFamily,
    this.maxLines = 1,
    this.onEditingComplete,
    this.onChanged,
    this.prefixIcon,
    this.prefixWidget,
    this.textAlign = TextAlign.start,
    this.suffixIcon,
    this.isFilled = false,
    this.fillColor,
    this.borderColor,
    this.borderRadius,
    this.labelDecoration,
    this.hintText,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  @override
  Widget build(BuildContext context) {
    final Color resolvedTextColor =
        widget.textColor ??
        (widget.isFilled ? AppColors.lightText : AppColors.lightOnPrimary);
    final Color resolvedFillColor = widget.fillColor ?? context.cardColor;
    final Color resolvedBorderColor = widget.borderColor ?? context.borderColor;

    return TextField(
      focusNode: widget.focusNode,
      textAlign: widget.textAlign ?? TextAlign.start,
      maxLines: widget.maxLines,
      enabled: widget.isEnabled ?? true,
      controller: widget.textEditingController,
      keyboardType: widget.keyboardType,
      cursorColor: resolvedTextColor,
      textInputAction: widget.action,
      onChanged: widget.onChanged,
      onTapOutside: (event) {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      onEditingComplete: widget.onEditingComplete == null
          ? () {
              if (widget.action == TextInputAction.done) {
                Get.focusScope!.unfocus();
              } else {
                Get.focusScope!.nextFocus();
              }
            }
          : () {
              widget.onEditingComplete!();
              Get.focusScope!.unfocus();
            },
      style: TextStyle(
        color: resolvedTextColor,
        fontSize: widget.fontSize ?? 16,
        fontFamily: widget.fontFamily,
      ),
      decoration: InputDecoration(
        label: widget.label == null
            ? null
            : Container(
                decoration: widget.labelDecoration,
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                child: Text(
                  widget.label ?? "",
                  style: TextStyle(
                    color: resolvedTextColor,
                    fontSize: widget.fontSize ?? 16,
                    fontFamily: widget.fontFamily,
                  ),
                ),
              ),
        hintText: widget.hintText,
        hintStyle: TextStyle(
          color: resolvedTextColor.withOpacity(0.5),
          fontSize: widget.fontSize ?? 16,
          fontFamily: widget.fontFamily,
        ),
        prefixIcon: widget.prefixWidget != null
            ? widget.prefixWidget
            : widget.prefixIcon == null
            ? null
            : Icon(widget.prefixIcon),
        suffixIcon: widget.suffixIcon,
        filled: widget.isFilled,
        fillColor: widget.isFilled ? resolvedFillColor : null,
        enabledBorder: widget.isFilled
            ? OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.all(Radius.circular(widget.borderRadius ?? 8)),
              )
            : OutlineInputBorder(
                borderSide: BorderSide(color: resolvedBorderColor, width: 0.8),
                borderRadius: BorderRadius.all(
                  Radius.circular(widget.borderRadius ?? 12),
                ),
              ),
        focusedBorder: widget.isFilled
            ? OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.all(Radius.circular(widget.borderRadius ?? 8)),
              )
            : OutlineInputBorder(
                borderSide: BorderSide(color: resolvedBorderColor, width: 0.8),
                borderRadius: BorderRadius.all(
                  Radius.circular(widget.borderRadius ?? 12),
                ),
              ),
        border: widget.isFilled
            ? OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.all(Radius.circular(widget.borderRadius ?? 8)),
              )
            : OutlineInputBorder(
                borderSide: BorderSide(color: resolvedBorderColor, width: 0.8),
                borderRadius: BorderRadius.all(
                  Radius.circular(widget.borderRadius ?? 12),
                ),
              ),
      ),
    );
  }
}
