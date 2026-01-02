// lib/theme/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  static Color get screenBackground => const Color(0xFF141414);
  static Color get dialogBackground => const Color(0xFF212121);
  static Color get primary => favoriteBlue;

  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color transparent = Color(0x00000000);
  static const Color amber = Color(0xFFFFC107);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color orange = Color(0xFFFF9800);
  static const Color blue = Color(0xFF2196F3);
  static const Color red = Color(0xFFF44336);
  static const Color green = Color(0xFF4CAF50);

  // Accent Colors
  static const Color accent = Color(0xFFCCBF2A);

  // Status Colors
  static const Color success = Color(0xFF2E7D32);

  static const Color error = Color(0xFFD32F2F);
  static const Color info = Color(0xFF334790);

  // Brand Colors
  static const Color brandPrimary = Color(0xFF004660);

  // Extended / UI specific colors
  static const Color cyanLight = Color(0xFFB0E6FA);
  static const Color cyanLighter = Color(0xFFE6F7FD);
  static const Color accentBorder = Color(0xFF00AFEF);
  static const Color accentBorder1 = Color(0xFF009ED7);
  static const Color featuredBackground = Color(0xFFF3E5F5);
  static const Color favoriteBlue = Color(0xFF0083B3);
  static const Color borderBlue = Color(0xFF008CBF);
  static const Color seeAllBlue = Color(0xFF0F4475);
  static const Color deepTeal = Color(0xFF004F6C);
  static const Color dangerPink = Color(0xFFFF2D55);
  static const Color greyC6 = Color(0xFFC6C6C6);
  static const Color leftRailBackground = Color(0xFFF7F3FF);
  static const Color chipSelected = Color(0xFFE6F2FF);
  static const Color bottomBarDanger = Color(0xFFFF3B30);
  static const Color borderF1 = Color(0xFFF1F1F1);
  static const Color borderEE = Color(0xFFEEEEEE);
  static const Color borderBB = Color(0xFFBBBBBB);
  static const Color grayAA = Color(0xFFAAAAAA);
  static const Color greenSaveColor = Color(0xFF00B24D);
  static const Color darkerGreyText = Color(0xFF6D6D6D);
  static const Color grey51 = Color(0xFF515151);

  // Light Theme Colors
  static const Color lightBackground = Color(0xFFFAFAFA);
  static const Color tACLightColor = Color(0xFFF9FCFF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCardBackground = Color(0xFFFFFFFF);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightSecondary = Color(0xFF5C6BC0);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF212121);
  static const Color lightTextSecondary = Color(0xFF757575);
  static const Color lightDivider = Color(0xFFE0E0E0);
  static const Color lightBorder = Color(0xFFE0E0E0);
  static const Color lightShadow = Color(0x1A000000);

  // Dark Theme Colors
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkCardBackground = Color(0xFF2D2D2D);
  static const Color darkPrimary = Color(0xFF7986CB);
  static const Color darkOnPrimary = Color(0xFF000000);
  static const Color darkSecondary = accent;
  static const Color darkOnSecondary = Color(0xFF000000);
  static const Color darkText = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFB3B3B3);
  static const Color darkDivider = Color(0xFF333333);
  static const Color darkBorder = Color(0xFF404040);
  static const Color darkShadow = Color(0x33000000);
}

extension AppColorsExtension on BuildContext {
  Color get primaryColor => Theme.of(this).brightness == Brightness.dark
      ? AppColors.darkPrimary
      : AppColors.primary;

  Color get secondaryColor => Theme.of(this).brightness == Brightness.dark
      ? AppColors.darkSecondary
      : AppColors.lightSecondary;

  Color get backgroundColor => Theme.of(this).brightness == Brightness.dark
      ? AppColors.darkBackground
      : AppColors.lightBackground;

  Color get dialogBackgroundColor => Theme.of(this).brightness == Brightness.dark
      ? AppColors.dialogBackground
      : AppColors.lightSurface;

  Color get surfaceColor => Theme.of(this).brightness == Brightness.dark
      ? AppColors.darkSurface
      : AppColors.lightSurface;

  Color get cardColor => Theme.of(this).brightness == Brightness.dark
      ? AppColors.darkCardBackground
      : AppColors.lightCardBackground;

  Color get textColor => Theme.of(this).brightness == Brightness.dark
      ? AppColors.darkText
      : AppColors.lightText;

  Color get textWhiteColor => AppColors.lightOnPrimary;

  Color get textSecondaryColor => Theme.of(this).brightness == Brightness.dark
      ? AppColors.darkTextSecondary
      : AppColors.lightTextSecondary;

  Color get dividerColor => Theme.of(this).brightness == Brightness.dark
      ? AppColors.darkDivider
      : AppColors.lightDivider;

  Color get borderColor => Theme.of(this).brightness == Brightness.dark
      ? AppColors.darkBorder
      : AppColors.lightBorder;

  Color get shadowColor => Theme.of(this).brightness == Brightness.dark
      ? AppColors.darkShadow
      : AppColors.lightShadow;
}

extension ColorExtentesions on Color {
  Color withAlphaOpacity(double val) => withAlpha((255.0 * val).round());
}
