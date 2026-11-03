import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/constants/app_messages.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/services/notification_service.dart';
import 'package:to_do_app/core/utils/validation_helper.dart';
import 'package:to_do_app/core/data/task_repository.dart';
import 'package:to_do_app/features/tasks/logic/tasks_state.dart';

class TasksCubit extends Cubit<TasksState> {
  final TaskRepository _repo;
  final NotificationService _notifications;

  TasksCubit(this._repo, this._notifications) : super(const TasksInitial());

  Future<void> load() async {
    emit(const TasksLoading());
    await _refresh();
  }

  DateTimeError save(
    TaskModel task, {
    bool validateDates = true,
    bool validateStart = true,
    bool validateEnd = true,
  }) {
    if (validateDates) {
      final error = DateTimeValidator.checkRange(
        task.startAt,
        task.endAt,
        validateStart: validateStart,
        validateEnd: validateEnd,
        startHasTime: task.startHasTime,
        endHasTime: task.endHasTime,
      );

      if (error != DateTimeError.none) {
        return error;
      }
    }

    return DateTimeError.none;
  }

  Future<bool> addTasks(
    List<TaskModel> tasks, {
    String? message,
  }) async {
    try {
      for (final task in tasks) {
        final saved = await _repo.insert(task);
        await _notifications.schedule(saved);
      }

      await _refresh(
        TaskMessage(
          message ??
              (tasks.length == 1
                  ? AppMessages.taskAdded
                  : AppMessages.tasksAdded(tasks.length)),
        ),
      );

      return true;
    } catch (e) {
      _fail(e);
      return false;
    }
  }

  Future<void> updateTask(TaskModel task) =>
      _persist(task, message: AppMessages.taskUpdated);

  Future<void> toggleStatus(TaskModel task) async {
    if (!task.isCompleted && task.subtasks.any((s) => !s.isCompleted)) {
      notify(AppMessages.finishSubtasks, isError: true);
      return;
    }

    await _persist(
      task.copyWith(
        status: task.isCompleted ? TaskStatus.pending : TaskStatus.completed,
      ),
    );
  }

  Future<void> toggleSubtask(
    TaskModel task,
    int index,
  ) async {
    if (index < 0 || index >= task.subtasks.length) return;

    final subtasks = [
      for (var i = 0; i < task.subtasks.length; i++)
        i == index ? task.subtasks[i].toggled() : task.subtasks[i],
    ];

    await _persist(
      task.copyWith(
        subtasks: subtasks,
        status: subtasks.resolveStatus(task.status),
      ),
    );
  }

  Future<void> deleteTask(int id) async {
    try {
      await _repo.delete(id);
      await _notifications.cancel(id);

      await _refresh(
        const TaskMessage(AppMessages.taskDeleted),
      );
    } catch (e) {
      _fail(e);
    }
  }

  void notify(String text, {bool isError = false}) {
    final current = state;

    if (current is TasksLoaded) {
      emit(
        TasksLoaded(
          current.tasks,
          message: TaskMessage(
            text,
            isError: isError,
          ),
        ),
      );
    }
  }

  Future<void> _persist(
    TaskModel task, {
    String? message,
  }) async {
    try {
      await _repo.update(task);
      await _notifications.schedule(task);

      await _refresh(
        message == null ? null : TaskMessage(message),
      );
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> _refresh([TaskMessage? message]) async {
    try {
      emit(
        TasksLoaded(
          await _repo.getAll(),
          message: message,
        ),
      );
    } catch (e) {
      _fail(e);
    }
  }

  void _fail(Object e) {
    if (state is TasksLoaded) {
      notify(
        AppMessages.genericError,
        isError: true,
      );
    } else {
      emit(TasksFailure(e.toString()));
    }
  }
}