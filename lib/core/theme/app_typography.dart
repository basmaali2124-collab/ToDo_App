import 'package:flutter/material.dart';
import 'package:to_do_app/core/theme/app_palette.dart';

abstract class AppTypography {
  static const String fontFamily = 'Inter';

  static TextTheme build(AppPalette p) {
    TextStyle style(
      double size,
      FontWeight weight,
      Color color,
      double height, {
      double? letterSpacing,
    }) =>
        TextStyle(
          fontFamily: fontFamily,
          fontSize: size,
          fontWeight: weight,
          color: color,
          height: height,
          letterSpacing: letterSpacing,
        );

    return TextTheme(
      displayLarge:
          style(28, FontWeight.w700, p.textMain, 1.15, letterSpacing: -0.5),
      titleLarge: style(22, FontWeight.w700, p.textMain, 1.25),
      titleMedium: style(16, FontWeight.w600, p.textMain, 1.3),
      bodyMedium: style(14, FontWeight.w400, p.textMain, 1.4),
      labelLarge: style(16, FontWeight.w500, p.textMain, 1.3),
      bodySmall: style(13, FontWeight.w500, p.textSecondary, 1.38),
      labelSmall: style(11, FontWeight.w500, p.textSecondary, 1.33),
    );
  }
}