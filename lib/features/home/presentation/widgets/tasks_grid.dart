import 'package:flutter/material.dart';
import 'package:to_do_app/core/constants/app_layout.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/features/home/presentation/widgets/task_card.dart';

class TasksGrid extends StatelessWidget {
  final List<TaskModel> tasks;

  const TasksGrid({super.key, required this.tasks});

  static int _columnsFor(double width) {
    if (width >= AppLayout.threeColumns) return 3;
    if (width >= AppLayout.twoColumns) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    const spacing = AppLayout.gridSpacing;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = _columnsFor(width);

        if (columns == 1) {
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tasks.length,
            separatorBuilder: (_, __) => const SizedBox(height: spacing),
            itemBuilder: (context, i) =>
                TaskCard(key: ValueKey(tasks[i].id), task: tasks[i]),
          );
        }

        final itemWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final task in tasks)
              SizedBox(
                width: itemWidth,
                child: TaskCard(key: ValueKey(task.id), task: task),
              ),
          ],
        );
      },
    );
  }
}