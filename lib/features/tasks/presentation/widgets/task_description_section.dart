import 'package:flutter/material.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/small_button.dart';

class TaskDescriptionSection extends StatelessWidget {
  final TaskModel task;
  final ValueChanged<String> onCopy;

  const TaskDescriptionSection({
    super.key,
    required this.task,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Description', style: textTheme.titleMedium)),
            if (task.hasDescription)
              SmallButton(
                icon: Icons.file_copy_outlined,
                onPressed: () => onCopy(task.description!),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (task.hasDescription)
          Text(task.description!, style: textTheme.bodyMedium)
        else
          Text('No description for this task.', style: textTheme.bodySmall),
      ],
    );
  }
}