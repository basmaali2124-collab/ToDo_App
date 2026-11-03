import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/core/utils/extensions.dart';
import 'package:to_do_app/core/widgets/app_pill.dart';
import 'package:to_do_app/features/home/presentation/widgets/tint_chip.dart';
import 'package:to_do_app/features/tasks/logic/tasks_cubit.dart';
import 'package:to_do_app/features/tasks/presentation/task_details.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;

  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final done = task.isCompleted;

    final hasAnyTime = (task.startAt != null && task.startHasTime) ||
        (task.endAt != null && task.endHasTime);

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: c.border),
      ),
      child: InkWell(
        onTap: () => context.toView(TaskDetails(task: task)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 14, 14, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                iconSize: 30,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                onPressed: () => context.read<TasksCubit>().toggleStatus(task),
                icon: Icon(
                  done ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: done ? c.green : c.textSecondary,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: done
                                ? textTheme.titleLarge?.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor: c.taskCompleted,
                                    color: c.taskCompleted,
                                  )
                                : textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(width: 8),
                        AppPill(
                          compact: true,
                          icon: Icons.flag_rounded,
                          text: task.priority.label,
                          color: task.priority.colorOf(c),
                        ),
                      ],
                    ),
                    if (task.hasDescription) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (task.startAt != null || task.endAt != null)
                          TintChip(
                            icon: Icons.schedule_rounded,
                            line1: task.dateLine,
                            line2: hasAnyTime ? task.timeLine : null,
                          ),
                        if (task.subtasks.isNotEmpty)
                          TintChip(
                            icon: Icons.checklist_rounded,
                            line1:
                                '${task.doneSubtasks}/${task.subtasks.length}',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}