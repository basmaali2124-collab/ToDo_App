import 'package:flutter/material.dart';
import 'package:to_do_app/core/theme/app_palette.dart';

class AppPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final bool compact;
  final bool filled;

  const AppPill({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
    this.compact = false,
    this.filled = false,
  });

@override
Widget build(BuildContext context) {
  final c = context.colors;
  final isDark = Theme.of(context).brightness == Brightness.dark;

  final foreground = isDark ? c.textMain : c.surface;

  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: compact ? 8 : 12,
      vertical: compact ? 3 : 6,
    ),
    decoration: BoxDecoration(
      color: filled ? color : color.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: compact ? 13 : 15, color: foreground),
        SizedBox(width: compact ? 4 : 6),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    ),
  );
}
}