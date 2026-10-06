import 'package:flutter/material.dart';
import 'package:oktop_app/core/utils/app_colors.dart';

/// The one theme of the app: color from [AppColors.seed], the font, the shapes and the touch sizes.
/// No screen sets its own color, font or radius; they read this theme.
abstract class AppTheme {
  static const String fontFamily = 'IBMPlexSansArabic';

  /// Corner radius of buttons, fields and cards.
  static const double radius = 12;

  /// Big touch targets: the vendor uses the phone in the sun, one-handed.
  static const double buttonHeight = 56;

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.seed).copyWith(
      primary: AppColors.brand,
      onPrimary: Colors.white,
      secondary: AppColors.accent,
      surface: AppColors.background,
      error: AppColors.expense,
    );
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.brand,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(buttonHeight),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(buttonHeight),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(radius)),
        filled: true,
        fillColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.brand.withValues(alpha: 0.12),
      ),
      dialogTheme: DialogThemeData(shape: shape),
    );
  }
}
