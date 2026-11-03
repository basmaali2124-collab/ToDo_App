import 'package:flutter/material.dart';
import 'package:to_do_app/core/theme/app_palette.dart';

enum FilterType { status, priority, category }

class FilterChipButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onPressed;
  final FilterType filterType;
  final IconData? icon;

  const FilterChipButton({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onPressed,
    required this.filterType,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    final (main, soft) = switch (filterType) {
      FilterType.status => (c.green, c.greenSoft),
      FilterType.priority => (c.pink, c.pinkSoft),
      FilterType.category => (c.blue, c.blueSoft),
    };

    final foreground = isSelected ? Colors.white : main;

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: isSelected ? main : soft,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: foreground),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: foreground,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}