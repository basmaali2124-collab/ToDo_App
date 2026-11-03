import 'package:flutter/material.dart';
import 'package:to_do_app/core/theme/app_palette.dart';

void showAppSnackBar(
  BuildContext context,
  String text, {
  bool isError = false,
  Duration duration = const Duration(seconds: 2),
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? context.colors.danger : null,
        duration: duration,
      ),
    );
}