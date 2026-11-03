import 'package:flutter/material.dart';

class AppPalette {
  final Color background;
  final Color surface;
  final Color border;
  final Color textMain;
  final Color textSecondary;
  final Color taskCompleted;
  final Color green;
  final Color greenSoft;
  final Color blue;
  final Color blueSoft;
  final Color pink;
  final Color pinkSoft;
  final Color danger;
  final Color dangerSoft;
  final Color upcoming;
  final Color upcomingBg;

  const AppPalette({
    required this.background,
    required this.surface,
    required this.border,
    required this.textMain,
    required this.textSecondary,
    required this.taskCompleted,
    required this.green,
    required this.greenSoft,
    required this.blue,
    required this.blueSoft,
    required this.pink,
    required this.pinkSoft,
    required this.danger,
    required this.dangerSoft,
    required this.upcoming,
    required this.upcomingBg,
  });

  static const light = AppPalette(
    background: Color(0xFFF2F3F7),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFE5E5EA),
    textMain: Color.fromARGB(255, 48, 48, 48),
    textSecondary: Color(0xFF8E8E93),
    taskCompleted: Color.fromARGB(255, 158, 158, 160),
    green: Color(0xFF32A64F),
    greenSoft: Color(0xFFE6F6EA),
    blue: Color(0xFF2874C6),
    blueSoft: Color(0xFFDFEDFD),
    pink: Color(0xFFA253D0),
    pinkSoft: Color(0xFFFCE4F3),
    danger: Color.fromARGB(255, 189, 36, 36),
    dangerSoft: Color(0xFFFDE8E7),
    upcoming: Color(0xFFFF9F0A),
    upcomingBg: Color(0xFFFFF1DC),
  );

  static const dark = AppPalette(
    background: Color(0xFF0E0F13),
    surface: Color(0xFF1C1D22),
    border: Color(0xFF2C2D33),
    textMain: Color.fromARGB(255, 199, 199, 204),
    textSecondary: Color(0xFF8E8E93),
    taskCompleted: Color(0xFF55565C),
    green: Color.fromARGB(255, 58, 142, 79),
    greenSoft: Color(0xFF16311F),
    blue: Color.fromARGB(255, 34, 108, 183),
    blueSoft: Color(0xFF14283F),
    pink: Color.fromARGB(255, 195, 112, 210),
    pinkSoft: Color.fromARGB(255, 63, 29, 50),
    danger: Color.fromARGB(255, 174, 58, 58),
    dangerSoft: Color(0xFF3A2020),
    upcoming: Color(0xFFFF9F0A),
    upcomingBg: Color(0xFF3A2D14),
  );
}

extension AppThemeContext on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  AppPalette get colors => isDark ? AppPalette.dark : AppPalette.light;
}