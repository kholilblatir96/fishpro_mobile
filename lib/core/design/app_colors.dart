import 'package:flutter/material.dart';

/// Single source of truth for FishPro light-mode color tokens.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF7F4F0);
  static const Color surfaceMuted = Color(0xFFF8FAFC);
  static const Color accentSoft = Color(0xFFEFF4FF);
  static const Color warningText = Color(0xFFB54708);
  static const Color yellowBadge = Color(0xFFFACC15);
  static const Color darkChip = Color(0xFF0B0F1A);
  static const Color cardShadow = Color(0x0F0A1640);
  static const Color fieldFill = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF0B1426);
  static const Color textSecondary = Color(0xFF5B6780);
  static const Color border = Color(0xFFD5DCEA);

  static const Color accent = Color(0xFF1D4ED8);
  static const Color accentBright = Color(0xFF2563EB);
  static const Color accentPressed = Color(0xFF1E40AF);
  static const Color link = Color(0xFF1D4ED8);

  static const Color error = Color(0xFFB42318);
  static const Color success = Color(0xFF067647);
  static const Color successBackground = Color(0xFFECFDF3);

  static const Color navyBand = Color(0xFF0A1640);
  static const Color navyGradientStart = Color(0xFF1A3F8F);
  static const Color navyGradientEnd = Color(0xFF0A1640);

  static const Color focusRing = Color(0x381D4ED8); // 22% accent

  // Dashboard status helpers
  static const Color warningAmber = Color(0xFFD97706);
}

/// Adaptive theme color helpers resolved from [BuildContext] brightness.
extension AppThemeColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get pageBg =>
      isDark ? const Color(0xFF0B1220) : AppColors.surface;

  Color get cardBg =>
      isDark ? const Color(0xFF131D33) : AppColors.background;

  Color get softPillBg =>
      isDark ? const Color(0xFF1C2944) : AppColors.surface;

  Color get fgPrimary =>
      isDark ? const Color(0xFFF1F5F9) : AppColors.textPrimary;

  Color get fgSecondary =>
      isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary;

  Color get dividerColor =>
      isDark ? const Color(0xFF1E293B) : AppColors.border;
}
