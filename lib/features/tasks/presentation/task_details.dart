import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/constants/app_layout.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/core/utils/extensions.dart';
import 'package:to_do_app/core/widgets/app_pill.dart';
import 'package:to_do_app/core/widgets/app_snack_bar.dart';
import 'package:to_do_app/features/tasks/logic/tasks_cubit.dart';
import 'package:to_do_app/features/tasks/logic/tasks_state.dart';
import 'package:to_do_app/features/tasks/presentation/delete_task.dart';
import 'package:to_do_app/features/tasks/presentation/task_form.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/bar_pill.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/created_at_info.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/subtask_checklist_card.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/task_dates_card.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/task_description_section.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/task_title_row.dart';

class TaskDetails extends StatefulWidget {
  final TaskModel task;
  const TaskDetails({super.key, required this.task});

  @override
  State<TaskDetails> createState() => _TaskDetailsState();
}

class _TaskDetailsState extends State<TaskDetails> {
  late TaskModel _lastKnown = widget.task;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return BlocConsumer<TasksCubit, TasksState>(
      listenWhen: (_, current) => current is TasksLoaded,
      listener: (context, state) {
        if (state is! TasksLoaded) return;
        final found = state.findById(widget.task.id);
        if (found != null) {
          _lastKnown = found;
        } else {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      builder: (context, state) {
        final task = state is TasksLoaded
            ? (state.findById(widget.task.id) ?? _lastKnown)
            : _lastKnown;

        return Scaffold(
          backgroundColor: c.surface,
          appBar: _appBar(context, task),
          body: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.formMaxWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppLayout.pagePadding,
                    16,
                    AppLayout.pagePadding,
                    32,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= AppLayout.wideForm;

                      return _buildBody(context, task, isWide: isWide);
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _appBar(BuildContext context, TaskModel task) {
    return AppBar(
      backgroundColor: context.colors.surface,
      automaticallyImplyLeading: false,
      toolbarHeight: 64,
      leadingWidth: 120,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16, top: 10, bottom: 10),
        child: BarPill(
          label: 'Done',
          onTap: () => Navigator.pop(context),
          icon: Icons.done_rounded,
        ),
      ),
      title: const Text('Task Details'),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
          child: SizedBox(
            height: 44,
            child: BarPill(
              icon: Icons.edit_outlined,
              label: 'Edit',
              onTap: () => context.toView(TaskForm(task: task)),
            ),
          ),
        ),
      ],
    );
  }

  void _copy(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    showAppSnackBar(context, 'Copied', duration: const Duration(seconds: 1));
  }

  Widget _buildBody(
    BuildContext context,
    TaskModel task, {
    required bool isWide,
  }) {
    final main = _mainColumn(context, task);
    final side = _sideColumn(context, task);

    final content = isWide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: main,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: side,
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [...main, ...side],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        content,
        const SizedBox(height: 16),
        _deleteButton(context, task),
      ],
    );
  }
List<Widget> _mainColumn(BuildContext context, TaskModel task) {
    final c = context.colors;

    return [
      TaskTitleRow(
        task: task,
        onCopy: () => _copy(context, task.title),
        onToggle: () => context.read<TasksCubit>().toggleStatus(task),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          AppPill(
            icon: Icons.outlined_flag_rounded,
            text: task.priority.label,
            color: task.priority.colorOf(c),
          ),
          AppPill(
            icon: task.category.icon,
            text: task.category.label,
            color: c.blue,
            filled: true,
          ),
        ],
      ),
      const SizedBox(height: 16),
      Divider(color: c.border, height: 1),
      const SizedBox(height: 20),
      TaskDescriptionSection(
        task: task,
        onCopy: (text) => _copy(context, text),
      ),
      const SizedBox(height: 24),
      if (task.subtasks.isNotEmpty) ...[
        SubtasksChecklistCard(
          subtasks: task.subtasks,
          onToggle: (i) => context.read<TasksCubit>().toggleSubtask(task, i),
        ),
        const SizedBox(height: 20),
      ],
    ];
  }

  List<Widget> _sideColumn(BuildContext context, TaskModel task) {
    final created = task.createdAt;

    return [
      TaskDatesCard(
        startAt: task.startAt,
        endAt: task.endAt,
        startHasTime: task.startHasTime,
        endHasTime: task.endHasTime,
        isCompleted: task.isCompleted,
      ),
      const SizedBox(height: 16),
      if (created != null) CreatedAtInfo(created: created),
    ];
  }

  Widget _deleteButton(BuildContext context, TaskModel task) {
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Center(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: c.dangerSoft,
            minimumSize: const Size(160, 48),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => DeleteTask.confirmAndDelete(context, task.id!),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline_rounded, color: c.danger),
              const SizedBox(width: 8),
              Text('Delete Task', style: TextStyle(color: c.danger)),
            ],
          ),
        ),
      ),
    );
  }
}
