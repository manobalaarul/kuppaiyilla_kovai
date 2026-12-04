import 'package:flutter/material.dart';

import '../theme/app_color_scheme.dart';

class AppColors {
  // Active dynamic color scheme (Sky Blue default)
  static AppColorSchemeData activeScheme = AppColorSchemeData.skyBlue;

  // Primary colors delegated to activeScheme
  static Color get primary => activeScheme.primary;
  static Color get primaryLight => activeScheme.accent;
  static Color get primaryDark => activeScheme.primary;
  static Color get primaryContainer => activeScheme.primary;

  // Backgrounds & Surfaces
  static const Color background = Colors.white;
  static Color get secondaryBackground => activeScheme.secondaryBackground;
  static const Color surface = Colors.white;
  static const Color cardBorder = Color(0xFFE5E7EB);

  // Accent & Status Colors
  static Color get accent => activeScheme.accent;
  static const Color completed = Color(0xFF10B981);
  static const Color inProgress = Color(0xFFF59E0B);
  static const Color pending = Color(0xFFF97316);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF0284C7);
  static const Color teal = Color(0xFF0284C7); // Replaced teal with Sky Blue

  // Text Colors
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);
  static const Color textWhite = Colors.white;
  static const Color textWhite70 = Color(0xB3FFFFFF);

  // Dark Theme specifics
  static const Color darkBackground = Color(0xFF121815);
  static const Color darkSurface = Color(0xFF1E2622);
  static const Color darkCardBorder = Color(0xFF2D3832);
  static const Color darkBorder = darkCardBorder;
  static const Color darkTextPrimary = textWhite;
  static const Color darkTextSecondary = textMuted;

  // Theme adaptive helpers
  static Color cardBg(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkSurface
      : Colors.white;

  static Color cardBorderColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkCardBorder
      : cardBorder;

  static Color textTitle(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? textWhite : textPrimary;

  static Color textSub(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? textMuted
      : textSecondary;

  static Color innerBoxBg(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF151C18)
      : const Color(0xFFF9FAFB);

  static Color dividerColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkCardBorder
      : const Color(0xFFF3F4F6);
}
