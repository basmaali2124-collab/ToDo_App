import 'package:flutter/material.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/theme/app_palette.dart';

class SubtasksChecklistCard extends StatelessWidget {
  final List<SubTask> subtasks;
  final ValueChanged<int> onToggle;

  const SubtasksChecklistCard({
    super.key,
    required this.subtasks,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Subtasks', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        for (int i = 0; i < subtasks.length; i++)
          _SubtaskRow(subtask: subtasks[i], onTap: () => onToggle(i)),
      ],
    );
  }
}

class _SubtaskRow extends StatelessWidget {
  final SubTask subtask;
  final VoidCallback onTap;

  const _SubtaskRow({required this.subtask, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final done = subtask.isCompleted;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Checkbox(
              value: done,
              onChanged: (_) => onTap(),
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                subtask.title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      decoration: done ? TextDecoration.lineThrough : null,
                      decorationColor: c.textSecondary,
                      color: done ? c.textSecondary : null,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}