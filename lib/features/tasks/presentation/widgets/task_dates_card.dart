import 'package:flutter/material.dart';
import 'package:to_do_app/core/constants/app_layout.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/features/tasks/logic/task_timing.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/section_card.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/time_block.dart';

class TaskDatesCard extends StatelessWidget {
  final DateTime? startAt;
  final DateTime? endAt;
  final bool startHasTime;
  final bool endHasTime;
  final bool isCompleted;

  const TaskDatesCard({
    super.key,
    required this.startAt,
    required this.endAt,
    this.startHasTime = false,
    this.endHasTime = false,
    this.isCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    final status = TaskTiming.status(
      startAt: startAt,
      endAt: endAt,
      startHasTime: startHasTime,
      endHasTime: endHasTime,
      isCompleted: isCompleted,
    );

    final (statusText, statusColor, statusBg, statusIcon) = switch (status) {
      TimeStatus.completed => (
          'Completed',
          c.green,
          c.greenSoft,
          Icons.check_circle_outline_rounded,
        ),
      TimeStatus.upcoming => (
          'Upcoming',
          c.upcoming,
          c.upcomingBg,
          Icons.schedule_rounded,
        ),
      TimeStatus.ongoing => (
          'In progress',
          c.blue,
          c.blueSoft,
          Icons.play_circle_outline_rounded,
        ),
      TimeStatus.ended => (
          'Ended',
          c.danger,
          c.dangerSoft,
          Icons.history_rounded,
        ),
      TimeStatus.notSet => (
          'Not set',
          c.textSecondary,
          c.border,
          Icons.more_time_rounded,
        ),
    };

    final hasStart = startAt != null;
    final hasEnd = endAt != null;
    final hasAnyDate = hasStart || hasEnd;

    final hasDuration = hasStart && hasEnd && startHasTime && endHasTime;

    return SectionCard(
      color: c.blueSoft.withValues(alpha: 0.35),
      borderColor: c.blue.withValues(alpha: 0.25),
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: c.blue,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.access_time_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Time Range',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(statusIcon, size: 14, color: statusColor),
                  const SizedBox(width: 4),
                  Text(
                    statusText,
                    style: textTheme.labelSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (!hasAnyDate)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.event_busy_rounded,
                    size: 28,
                    color: c.textSecondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No time set',
                    style: textTheme.bodyMedium?.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final starts = TimeBlock(
                label: 'Starts',
                icon: Icons.play_circle_fill_rounded,
                color: c.green,
                value: startAt,
                hasTime: startHasTime,
              );

              final ends = TimeBlock(
                label: 'Ends',
                icon: Icons.stop_circle_rounded,
                color: c.danger,
                value: endAt,
                hasTime: endHasTime,
              );

              if (constraints.maxWidth < AppLayout.stackFields) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasStart) starts,
                    if (hasStart && hasEnd) const SizedBox(height: 14),
                    if (hasEnd) ends,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasStart) Expanded(child: starts),
                  if (hasStart && hasEnd)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 28,
                        left: 8,
                        right: 8,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 20,
                        color: c.textSecondary,
                      ),
                    ),
                  if (hasEnd) Expanded(child: ends),
                ],
              );
            },
          ),
        if (hasDuration) ...[
          const SizedBox(height: 14),
          Divider(height: 1, color: c.border),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                Icons.hourglass_bottom_rounded,
                size: 20,
                color: c.pink,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Duration', style: textTheme.labelSmall),
                  Text(
                    TaskTiming.formatDuration(endAt!.difference(startAt!)),
                    style: textTheme.titleMedium,
                  ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }
}