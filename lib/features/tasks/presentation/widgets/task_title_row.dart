import 'package:flutter/material.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/small_button.dart';

class TaskTitleRow extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onCopy;
  final VoidCallback onToggle;

  const TaskTitleRow({
    super.key,
    required this.task,
    required this.onCopy,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final done = task.isCompleted;

    return Row(
      children: [
        Expanded(
          child: Text(
            task.title,
            style: textTheme.titleLarge?.copyWith(
              decoration: done ? TextDecoration.lineThrough : null,
              decorationColor: c.taskCompleted,
              color: done ? c.taskCompleted : null,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SmallButton(
          icon: Icons.file_copy_outlined,
          onPressed: onCopy,
        ),
        SmallButton(
          icon: done
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          color: done ? c.green : c.textSecondary,
          onPressed: onToggle,
        ),
      ],
    );
  }
}