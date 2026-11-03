import 'package:flutter/material.dart';
import 'package:to_do_app/core/utils/formats.dart';

class TimeBlock extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final DateTime? value;
  final bool hasTime;

  const TimeBlock({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.value,
    required this.hasTime,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (value == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(label, style: textTheme.labelSmall),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          AppFormats.date.format(value!),
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        if (hasTime)
          Text(
            AppFormats.time.format(value!),
            style: textTheme.titleLarge?.copyWith(color: color),
          )
        else
          Text(
            'No time selected',
            style: textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}