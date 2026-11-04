import 'package:flutter/material.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/features/home/logic/home_state.dart';
import 'package:to_do_app/features/home/presentation/widgets/tasks_grid.dart';
import 'package:to_do_app/core/utils/date_bucket.dart';
class GroupedTasks extends StatelessWidget {
  final HomeState home;
  final List<TaskModel> tasks;

  const GroupedTasks({super.key, required this.home, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final grouped = home.groupByDate(tasks);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in grouped.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4, bottom: 4),
            child: Text(
              '${entry.key.label} (${entry.value.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: entry.key == DateBucket.overdue
                        ? c.danger
                        : c.textSecondary,
                  ),
            ),
          ),
          TasksGrid(tasks: entry.value),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}