import 'package:flutter/material.dart';
import 'package:to_do_app/core/theme/app_palette.dart';

class BarPill extends StatelessWidget {
  final IconData? icon;
  final String label;
  final VoidCallback onTap;

  const BarPill({super.key, this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Material(
      color: c.background,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: c.textMain),
                const SizedBox(width: 8),
              ],
              Text(label, style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}