import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomText extends StatelessWidget {
  final String text;
  final double fontSize;
  final double? height;
  final FontWeight fontWeight;
  final Color color;
  final TextAlign textAlign;
  final bool underLineDecoration;
  final bool isItalic;
  final bool isMont;
  final TextOverflow? overflow;
  final int? maxLine;
  final TextStyle? style;

  const CustomText({
    required this.text,
    this.fontSize = 14,
    this.height,
    this.fontWeight = FontWeight.normal,
    this.color = Colors.black,
    this.textAlign = TextAlign.left,
    this.underLineDecoration = false,
    this.isMont = false,
    this.isItalic = false,
    this.overflow,
    this.maxLine,
    this.style,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text.tr,
      textAlign: textAlign,
      overflow: overflow,
      maxLines: maxLine,
      style: style ??
          TextStyle(
            color: color,
            fontWeight: fontWeight,
            fontSize: fontSize,
            decoration: underLineDecoration ? TextDecoration.underline : null,
            decorationStyle: underLineDecoration ? TextDecorationStyle.dotted : null,
            decorationColor: underLineDecoration ? color : null,
            fontStyle: isItalic ? FontStyle.italic : null,
            height: height,
            overflow: overflow,
          ),
    );
  }
}

