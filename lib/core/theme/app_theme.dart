import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_palette.dart';

class AppBreakpoints {
  AppBreakpoints._();
  static bool isMobile(double w) => w < 600;
  static bool isTablet(double w) => w >= 600 && w < 1024;
  static bool isDesktop(double w) => w >= 1024;
}

class AppRadius {
  AppRadius._();
  static const frame = 30.0;
  static const cardLg = 28.0;
  static const cardSm = 18.0;
  static const input = 14.0;
  static const pill = 999.0;
}

class AppSpacing {
  AppSpacing._();
  static const gap = 14.0;
  static const gapMobile = 10.0;
  static const cardPadding = 24.0;
  static const cardPaddingMobile = 16.0;
}

class AppTheme {
  AppTheme._();
  static ThemeData light() => _build(Brightness.light, AppPalette.light);
  static ThemeData dark() => _build(Brightness.dark, AppPalette.dark);

  static ThemeData _build(Brightness brightness, AppPalette p) {
    final isDark = brightness == Brightness.dark;
    final base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: p.page,
    );
    final text = base.textTheme.apply(
      fontFamily: 'Inter',
      bodyColor: p.text,
      displayColor: p.text,
    );
    return base.copyWith(
      extensions: [p],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.accent,
        onPrimary: Colors.white,
        secondary: AppColors.accentCircle,
        onSecondary: Colors.white,
        error: const Color(0xFFDC2626),
        onError: Colors.white,
        surface: p.page,
        onSurface: p.text,
      ),
      textTheme: text.copyWith(
        headlineLarge: text.headlineLarge?.copyWith(
          fontSize: 52,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.4,
          height: 1.05,
        ),
        displayMedium: text.displayMedium?.copyWith(
          fontSize: 42,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.0,
          height: 1.08,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerColor: p.frameBorder,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkInputFill : AppColors.inputFill,
        hintStyle: TextStyle(
          color: (isDark ? AppColors.darkSecondary : AppColors.lightSecondary).withValues(alpha: 0.72),
          fontSize: 14,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(color: isDark ? const Color(0x28FFFFFF) : const Color(0x18000000)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(color: isDark ? const Color(0x24FFFFFF) : const Color(0x14000000)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: Color(0xFFDC2626)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.4),
        ),
      ),
    );
  }
}
