import 'package:flutter/material.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/core/utils/validation_helper.dart';
import 'package:to_do_app/features/tasks/logic/schedule_errors.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/date_time_row.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/field_label.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/section_card.dart';

class TaskScheduleCard extends StatelessWidget {
  final DateTime? start;
  final DateTime? end;

  final bool startHasTime;
  final bool endHasTime;

  final DateTimeError error;

  final ValueChanged<DateTime?> onStartChanged;
  final ValueChanged<DateTime?> onEndChanged;

  final ValueChanged<DateTime?> onStartTimeChanged;
  final ValueChanged<DateTime?> onEndTimeChanged;

  const TaskScheduleCard({
    super.key,
    required this.start,
    required this.end,
    required this.startHasTime,
    required this.endHasTime,
    required this.error,
    required this.onStartChanged,
    required this.onEndChanged,
    required this.onStartTimeChanged,
    required this.onEndTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final errors = ScheduleErrors.from(
      error,
      start: start,
      end: end,
      startHasTime: startHasTime,
      endHasTime: endHasTime,
    );

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final s = start;

    return SectionCard(
      children: [
        _ScheduleSection(
          label: 'Start',
          addLabel: 'Add start date',
          value: start,
          hasTime: startHasTime,
          dateError: errors.startDate,
          timeError: errors.startTime,
          onAdd: () => onStartChanged(today),
          onRemove: () => onStartChanged(null),
          onChanged: onStartChanged,
          onTimeChanged: onStartTimeChanged,
        ),
        const SizedBox(height: 16),
        _ScheduleSection(
          label: 'End',
          addLabel: 'Add end date',
          value: end,
          hasTime: endHasTime,
          dateError: errors.endDate,
          timeError: errors.endTime,
          onAdd: () => onEndChanged(
            s == null ? today : DateTime(s.year, s.month, s.day),
          ),
          onRemove: () => onEndChanged(null),
          onChanged: onEndChanged,
          onTimeChanged: onEndTimeChanged,
        ),
      ],
    );
  }
}

class _ScheduleSection extends StatelessWidget {
  final String label;
  final String addLabel;
  final DateTime? value;
  final bool hasTime;
  final String? dateError;
  final String? timeError;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final ValueChanged<DateTime?> onChanged;
  final ValueChanged<DateTime?> onTimeChanged;

  const _ScheduleSection({
    required this.label,
    required this.addLabel,
    required this.value,
    required this.hasTime,
    required this.dateError,
    required this.timeError,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    required this.onTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final v = value;

        if (v == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label),
          ElevatedButton.icon(
            
            onPressed: onAdd,
            style: ElevatedButton.styleFrom(
              side: BorderSide(color: context.colors.border),
              backgroundColor: context.colors.surface,
              foregroundColor: context.colors.textSecondary,
              minimumSize: Size.zero, 
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(addLabel),
          ),
        ],
      );
    }

        return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: FieldLabel(label)),
            TextButton(
              onPressed: onRemove,
              child: const Text('Remove'),
            ),
          ],
        ),
        DateTimeRow(
          value: v,
          hasTime: hasTime,
          dateError: dateError,
          timeError: timeError,
          onChanged: (date) => date == null ? onRemove() : onChanged(date),
          onTimeChanged: onTimeChanged,
        ),
      ],
    );
  }
}