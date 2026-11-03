import 'package:flutter/material.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/core/utils/formats.dart';

class CreatedAtInfo extends StatelessWidget {
  final DateTime created;

  const CreatedAtInfo({super.key, required this.created});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.calendar_month_sharp,
          size: 30,
          color: context.colors.textSecondary,
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Created', style: textTheme.labelSmall),
            Text(
              '${AppFormats.date.format(created)} at '
              '${AppFormats.time.format(created)}',
              style: textTheme.titleSmall,
            ),
          ],
        ),
      ],
    );
  }
}