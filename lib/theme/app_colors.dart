// lib/theme/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  static Color get screenBackground => const Color(0xFF141414);
  static Color get dialogBackground => const Color(0xFF212121);
  static Color get primary => const Color(0xFFFFFFFF);
  static const Color secondaryBlue = Color(0xFF5C6BC0);
  static const Color darkBlue = Color(0xFF1A237E);
  static const Color lightBlue = Color(0xFF7986CB);

  // Accent Colors
  static const Color accent = Color(0xFFCCBF2A);
  static const Color accentVariant = Color(0xFFFF8A50);
  static const Color accentDark = Color(0xFFE65100);

  // Status Colors
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF57C00);
  static const Color error = Color(0xFFD32F2F);
  static const Color info = Color(0xFF334790);

  // Brand Colors
  static const Color brandPrimary = Color(0xFF004660);

  // Light Theme Colors
  static const Color lightBackground = Color(0xFFFAFAFA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCardBackground = Color(0xFFFFFFFF);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightSecondary = secondaryBlue;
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
  static const Color darkPrimary = lightBlue;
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
