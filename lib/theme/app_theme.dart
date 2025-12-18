// lib/theme/app_theme.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class AppTheme {
  static const String fontFamily = 'Inter'; // You can use your preferred font

  // Build text theme
  static TextTheme _buildTextTheme(Color primaryColor, Color secondaryColor) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: primaryColor,
        fontFamily: fontFamily,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: primaryColor,
        fontFamily: fontFamily,
      ),
      displaySmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: primaryColor,
        fontFamily: fontFamily,
      ),
      headlineMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: primaryColor,
        fontFamily: fontFamily,
      ),
      headlineSmall: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: primaryColor,
        fontFamily: fontFamily,
      ),
      titleLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: primaryColor,
        fontFamily: fontFamily,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: primaryColor,
        fontFamily: fontFamily,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: secondaryColor,
        fontFamily: fontFamily,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: secondaryColor,
        fontFamily: fontFamily,
      ),
    );
  }

  // Light Theme
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.lightOnPrimary,
      secondary: AppColors.lightSecondary,
      onSecondary: AppColors.lightOnSecondary,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightText,
      error: AppColors.error,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: Brightness.light,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.lightBackground,
      textTheme: _buildTextTheme(AppColors.lightText, AppColors.lightTextSecondary),

      // // App Bar Theme
      // appBarTheme: AppBarTheme(
      //   backgroundColor: AppColors.primary,
      //   foregroundColor: AppColors.black,
      //   elevation: 0,
      //   centerTitle: true,
      //   systemOverlayStyle: Platform.isIOS
      //       ? SystemUiOverlayStyle.dark
      //       : SystemUiOverlayStyle.light,
      //   titleTextStyle: const TextStyle(
      //     fontSize: 18,
      //     fontWeight: FontWeight.w600,
      //     color: AppColors.black,
      //     fontFamily: fontFamily,
      //   ),
      // ),

      // // Card Theme
      // cardTheme: const CardThemeData(
      //   color: AppColors.lightCardBackground,
      //   elevation: 2,
      //   shadowColor: AppColors.lightShadow,
      //   shape: RoundedRectangleBorder(
      //     borderRadius: BorderRadius.all(Radius.circular(16)),
      //   ),
      // ),

      // // Elevated Button Theme
      // elevatedButtonTheme: ElevatedButtonThemeData(
      //   style: ElevatedButton.styleFrom(
      //     backgroundColor: AppColors.primary,
      //     foregroundColor: AppColors.lightOnPrimary,
      //     elevation: 2,
      //     shadowColor: AppColors.lightShadow,
      //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      //     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      //     textStyle: const TextStyle(
      //       fontSize: 16,
      //       fontWeight: FontWeight.w600,
      //       fontFamily: fontFamily,
      //     ),
      //   ),
      // ),

      // // Input Decoration Theme
      // inputDecorationTheme: InputDecorationTheme(
      //   filled: true,
      //   fillColor: AppColors.lightSurface,
      //   border: const OutlineInputBorder(
      //     borderRadius: BorderRadius.all(Radius.circular(12)),
      //     borderSide: BorderSide(color: AppColors.lightBorder),
      //   ),
      //   enabledBorder: const OutlineInputBorder(
      //     borderRadius: BorderRadius.all(Radius.circular(12)),
      //     borderSide: BorderSide(color: AppColors.lightBorder),
      //   ),
      //   focusedBorder: OutlineInputBorder(
      //     borderRadius: const BorderRadius.all(Radius.circular(12)),
      //     borderSide: BorderSide(color: AppColors.primary, width: 2),
      //   ),
      //   errorBorder: const OutlineInputBorder(
      //     borderRadius: BorderRadius.all(Radius.circular(12)),
      //     borderSide: BorderSide(color: AppColors.error),
      //   ),
      //   contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      //   labelStyle: const TextStyle(
      //     color: AppColors.lightTextSecondary,
      //     fontFamily: fontFamily,
      //   ),
      //   hintStyle: const TextStyle(
      //     color: AppColors.lightTextSecondary,
      //     fontFamily: fontFamily,
      //   ),
      // ),

      // // Icon Theme
      // iconTheme: const IconThemeData(color: AppColors.lightTextSecondary),
    );
  }

  // Dark Theme
  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkOnPrimary,
      secondary: AppColors.darkSecondary,
      onSecondary: AppColors.darkOnSecondary,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkText,
      error: AppColors.error,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.darkBackground,
      textTheme: _buildTextTheme(AppColors.darkText, AppColors.darkTextSecondary),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: Platform.isIOS
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.light,
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.darkText,
          fontFamily: fontFamily,
        ),
      ),

      // Card Theme
      cardTheme: const CardThemeData(
        color: AppColors.darkCardBackground,
        elevation: 4,
        shadowColor: AppColors.darkShadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkPrimary,
          foregroundColor: AppColors.darkOnPrimary,
          elevation: 4,
          shadowColor: AppColors.darkShadow,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: fontFamily,
          ),
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCardBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: AppColors.darkPrimary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: AppColors.error),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: TextStyle(color: AppColors.darkTextSecondary, fontFamily: fontFamily),
        hintStyle: TextStyle(color: AppColors.darkTextSecondary, fontFamily: fontFamily),
      ),

      // Icon Theme
      iconTheme: const IconThemeData(color: AppColors.darkTextSecondary),
    );
  }
}
