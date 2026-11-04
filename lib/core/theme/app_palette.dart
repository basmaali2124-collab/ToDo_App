import 'package:flutter/material.dart';

/// Palette rules:
/// - [blue] is the ONLY accent: buttons, mic, selected filter, category chip.
/// - Priority colors are semantic and used for priority only:
///   Low = green, Medium = amber, High = danger.
/// - [upcoming] is a status, so it uses the accent blue (not a 4th hue).
/// - Dates / secondary chips use [neutralSoft] + [textSecondary].
/// - Every *Soft color is the same hue as its foreground, at low opacity.
class AppPalette {
  final Color background;
  final Color surface;
  final Color border;
  final Color textMain;
  final Color textSecondary;
  final Color taskCompleted;
  final Color neutralSoft; // NEW: neutral chip background (dates, etc.)
  final Color green; // priority: Low
  final Color greenSoft;
  final Color amber; // NEW — priority: Medium
  final Color amberSoft; // NEW
  final Color blue; // primary accent
  final Color blueSoft;
  final Color pink; // secondary accent (purple) — categories
  final Color pinkSoft;
  final Color danger; // priority: High, delete, recording
  final Color dangerSoft;
  final Color upcoming; // status badge (uses accent blue)
  final Color upcomingBg;

  const AppPalette({
    required this.background,
    required this.surface,
    required this.border,
    required this.textMain,
    required this.textSecondary,
    required this.taskCompleted,
    required this.neutralSoft,
    required this.green,
    required this.greenSoft,
    required this.amber,
    required this.amberSoft,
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
    background: Color(0xFFF5F6F8),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFE6E8EC),
    textMain: Color(0xFF1F2328),
    textSecondary: Color(0xFF7D838C),
    taskCompleted: Color(0xFFA8ADB5),
    neutralSoft: Color(0xFFEEF0F3),
    green: Color(0xFF2E9B6B),
    greenSoft: Color(0xFFE5F4ED),
    amber: Color(0xFFB7791F),
    amberSoft: Color(0xFFFCF1DC),
    blue: Color(0xFF2F74D0),
    blueSoft: Color(0xFFEAF1FB),
    pink: Color(0xFF8E5BD0),
    pinkSoft: Color(0xFFF1EAFA),
    danger: Color(0xFFC84A4A),
    dangerSoft: Color(0xFFFBEAEA),
    upcoming: Color(0xFF2F74D0),
    upcomingBg: Color(0xFFEAF1FB),
  );

  static const dark = AppPalette(
    background: Color(0xFF0F1013),
    surface: Color(0xFF1B1C21),
    border: Color(0xFF2B2D33),
    textMain: Color(0xFFE6E8EB),
    textSecondary: Color(0xFF8E939B),
    taskCompleted: Color(0xFF5A5D64),
    neutralSoft: Color(0xFF26282E),
    green: Color(0xFF4CB88A),
    greenSoft: Color(0xFF15302A),
    amber: Color(0xFFE0A84A),
    amberSoft: Color(0xFF3A2F17),
    blue: Color(0xFF3F82DB),
    blueSoft: Color(0xFF1A2B44),
    pink: Color(0xFFB38AE8),
    pinkSoft: Color(0xFF2D2340),
    danger: Color(0xFFE07070),
    dangerSoft: Color(0xFF3A2224),
    upcoming: Color(0xFF6FA5EC),
    upcomingBg: Color(0xFF1A2B44),
  );
}

extension AppThemeContext on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  AppPalette get colors => isDark ? AppPalette.dark : AppPalette.light;
}