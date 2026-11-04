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

    final main = switch (filterType) {
      FilterType.status => c.blue.withValues(alpha: 0.8),
      FilterType.priority => c.pink,
      FilterType.category => c.blue,
    };

    // غير المختار محايد، والمختار بس هو اللي ياخد اللون
    final foreground = isSelected ? Colors.white : c.textSecondary;

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: isSelected ? main : c.surface,
        shape: StadiumBorder(
          side: isSelected ? BorderSide.none : BorderSide(color: c.border),
        ),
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