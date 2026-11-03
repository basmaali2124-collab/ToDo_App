import 'package:flutter/material.dart';
import 'package:to_do_app/core/theme/app_palette.dart';

class SmallButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color? color;

  const SmallButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      iconSize: 22,
      padding: const EdgeInsets.all(6),
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
      icon: Icon(icon, color: color ?? context.colors.blue),
    );
  }
}