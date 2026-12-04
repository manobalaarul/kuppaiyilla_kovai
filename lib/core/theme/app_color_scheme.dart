import 'package:flutter/material.dart';

enum AppThemeColor {
  skyBlue('skyBlue', 'Sky Blue'),
  blue('blue', 'Blue'),
  brownRed('brownRed', 'Brown / Red'),
  maroon('maroon', 'Maroon');

  final String key;
  final String label;
  const AppThemeColor(this.key, this.label);
}

class AppColorSchemeData {
  final AppThemeColor themeColor;
  final String name;
  final Color primary;
  final Color secondaryBackground;
  final Color accent;

  const AppColorSchemeData({
    required this.themeColor,
    required this.name,
    required this.primary,
    required this.secondaryBackground,
    required this.accent,
  });

  static const skyBlue = AppColorSchemeData(
    themeColor: AppThemeColor.skyBlue,
    name: 'Sky Blue',
    primary: Color(0xFF0074D0),
    secondaryBackground: Color(0xFFD6EAF8),
    accent: Color(0xFF0E526E),
  );

  static const blue = AppColorSchemeData(
    themeColor: AppThemeColor.blue,
    name: 'Blue',
    primary: Color(0xFF0E526E),
    secondaryBackground: Color(0xFFC3D7E0),
    accent: Color(0xFF0074D0),
  );

  static const brownRed = AppColorSchemeData(
    themeColor: AppThemeColor.brownRed,
    name: 'Brown / Red',
    primary: Color(0xFF910101),
    secondaryBackground: Color(0xFFF2D7D5),
    accent: Color(0xFFE10000),
  );

  static const maroon = AppColorSchemeData(
    themeColor: AppThemeColor.maroon,
    name: 'Maroon',
    primary: Color(0xFF2F1112),
    secondaryBackground: Color(0xFFBFBCBC),
    accent: Color(0xFF3D5462),
  );

  static const List<AppColorSchemeData> allSchemes = [
    skyBlue,
    blue,
    brownRed,
    maroon,
  ];

  static AppColorSchemeData fromThemeColor(AppThemeColor color) {
    switch (color) {
      case AppThemeColor.skyBlue:
        return skyBlue;
      case AppThemeColor.blue:
        return blue;
      case AppThemeColor.brownRed:
        return brownRed;
      case AppThemeColor.maroon:
        return maroon;
    }
  }

  static AppColorSchemeData fromKey(String? key) {
    if (key == null || key == 'teal' || key == 'green') return skyBlue;
    for (final s in allSchemes) {
      if (s.themeColor.key == key) return s;
    }
    return skyBlue;
  }
}
