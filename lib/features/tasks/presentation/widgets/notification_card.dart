import 'package:flutter/material.dart';
import 'package:to_do_app/core/theme/app_palette.dart';

class NotificationHintCard extends StatelessWidget {
  const NotificationHintCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Card(
      color: c.greenSoft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.notifications_none, color: c.green),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'A gentle notification will be sent when the task ends.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}