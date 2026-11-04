import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/constants/app_layout.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/core/utils/validation_helper.dart';
import 'package:to_do_app/features/tasks/logic/task_form_controller.dart';
import 'package:to_do_app/features/tasks/logic/tasks_cubit.dart';
import 'package:to_do_app/features/tasks/presentation/delete_task.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/form_action_button.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/notification_card.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/responsive_form.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/subtask_section.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/task_app_bar.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/task_info_card.dart';
import 'package:to_do_app/features/tasks/presentation/widgets/task_schedule_card.dart';

class TaskForm extends StatefulWidget {
  final TaskModel? task;

  const TaskForm({
    super.key,
    this.task,
  });

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  late final TaskFormController _form = TaskFormController(task: widget.task);

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    final startChanged = _form.startChanged;
    final endChanged = _form.endChanged;
    final cubit = context.read<TasksCubit>();
    final task = _form.buildTask();

    final error = cubit.save(
      task,
      validateDates: startChanged || endChanged,
      validateStart: startChanged,
      validateEnd: endChanged,
    );

    if (error != DateTimeError.none) {
      _form.setDateError(error);
      return;
    }

    _saving = true;
    try {
      if (_form.isEdit) {
        await cubit.updateTask(task);
      } else {
        final ok = await cubit.addTasks([task]);
        if (!ok) return; 
      }
    } finally {
      _saving = false;
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return ListenableBuilder(
      listenable: _form,
      builder: (context, _) {
        final isEdit = _form.isEdit;

        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            appBar: taskFormAppBar(
              context,
              isEdit ? 'Edit Task' : 'New Task',
            ),
            body: SingleChildScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                AppLayout.pagePadding,
                24,
                AppLayout.pagePadding,
                24 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Form(
                key: _formKey,
                child: ResponsiveForm(
                  header: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      isEdit ? 'Edit Task Details' : "What's on your mind",
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                  ),
                  firstColumn: [
                    TaskInfoCard(
                      titleController: _form.title,
                      descriptionController: _form.description,
                      priority: _form.priority,
                      category: _form.category,
                      onPriorityChanged: _form.setPriority,
                      onCategoryChanged: _form.setCategory,
                    ),
                    const SizedBox(height: 16),
                    SubtaskSection(
                      subtasks: _form.subtasks,
                      controller: _form.subtaskInput,
                      onAdd: _form.addSubtask,
                      onRemove: _form.removeSubtask,
                    ),
                  ],
                  secondColumn: [
                    TaskScheduleCard(
                      start: _form.start,
                      end: _form.end,
                      startHasTime: _form.startHasTime,
                      endHasTime: _form.endHasTime,
                      error: _form.dateError,
                      onStartChanged: _form.setStart,
                      onEndChanged: _form.setEnd,
                      onStartTimeChanged: _form.setStartTime,
                      onEndTimeChanged: _form.setEndTime,
                    ),
                    const SizedBox(height: 16),
                    const NotificationHintCard(),
                  ],
                  actions: [
                    FormActionButton(
                      icon: Icons.check_rounded,
                      label: isEdit ? 'Save Changes' : 'Save Task',
                      onPressed: _save,
                    ),
                    if (isEdit)
                      FormActionButton(
                        icon: Icons.delete_outline_rounded,
                        label: 'Delete Task',
                        onPressed: () async {
                          final deleted = await DeleteTask.confirmAndDelete(
                            context,
                            widget.task!.id!,
                          );

                          if (deleted && context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.background,
                          foregroundColor: c.danger,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}