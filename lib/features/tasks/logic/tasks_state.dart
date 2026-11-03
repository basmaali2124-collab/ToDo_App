import 'package:to_do_app/core/models/task_model.dart';

class TaskMessage {
  final String text;
  final bool isError;

  const TaskMessage(this.text, {this.isError = false});
}

sealed class TasksState {
  const TasksState();
}

class TasksInitial extends TasksState {
  const TasksInitial();
}

class TasksLoading extends TasksState {
  const TasksLoading();
}

class TasksFailure extends TasksState {
  final String message;

  const TasksFailure(this.message);
}

class TasksLoaded extends TasksState {
  final List<TaskModel> tasks;
  final TaskMessage? message;

  const TasksLoaded(this.tasks, {this.message});

  int get total => tasks.length;
TaskModel? findById(int? id) {
    for (final t in tasks) {
      if (t.id == id) return t;
    }
    return null;
  }
}