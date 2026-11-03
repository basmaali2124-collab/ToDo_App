import 'package:flutter/material.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/utils/validation_helper.dart';

class TaskFormController extends ChangeNotifier {
  TaskFormController({TaskModel? task})
    : original = task,
      title = TextEditingController(text: task?.title),
      description = TextEditingController(text: task?.description),
      subtaskInput = TextEditingController(),
      _start = task?.startAt,
      _end = task?.endAt,
      _startHasTime = task?.startAt != null && task!.startHasTime,
      _endHasTime = task?.endAt != null && task!.endHasTime,
      _priority = task?.priority ?? TaskPriority.low,
      _category = task?.category ?? TaskCategory.others,
      _subtasks = List.of(task?.subtasks ?? const <SubTask>[]);

  final TaskModel? original;
  final TextEditingController title;
  final TextEditingController description;
  final TextEditingController subtaskInput;
  final List<SubTask> _subtasks;
  DateTime? _start;
  DateTime? _end;
  bool _startHasTime;
  bool _endHasTime;
  TaskPriority _priority;
  TaskCategory _category;

  DateTimeError _dateError = DateTimeError.none;
  bool get isEdit => original != null;
  DateTime? get start => _start;
  DateTime? get end => _end;
  bool get startHasTime => _startHasTime;
  bool get endHasTime => _endHasTime;
  TaskPriority get priority => _priority;
  TaskCategory get category => _category;
  List<SubTask> get subtasks => _subtasks;
  DateTimeError get dateError => _dateError;

  bool get startChanged {
    final o = original;
    return o == null ||
        _start != o.startAt ||
        (_start != null && _startHasTime != o.startHasTime);
  }

  bool get endChanged {
    final o = original;
    return o == null ||
        _end != o.endAt ||
        (_end != null && _endHasTime != o.endHasTime);
  }

  void setPriority(TaskPriority value) {
    _priority = value;
    notifyListeners();
  }

  void setCategory(TaskCategory value) {
    _category = value;
    notifyListeners();
  }

  void addSubtask() {
    final text = subtaskInput.text.trim();
    if (text.isEmpty) return;
    _subtasks.add(SubTask(title: text));
    subtaskInput.clear();
    notifyListeners();
  }

  void removeSubtask(int index) {
    _subtasks.removeAt(index);
    notifyListeners();
  }

  static int _dayDiff(DateTime a, DateTime b) {
    return DateTime.utc(b.year,b.month,b.day,).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
  }
  void setStart(DateTime? value) {
    final oldStart = _start;
    final oldEnd = _end;
    if (value == null) {
      _start = null;
      _startHasTime = false;
    } else if (oldStart == null) {
      _start = DateTime(value.year, value.month, value.day);
      _startHasTime = false;
    } else {_start = value;
      if (oldEnd != null) {
        final shift = _dayDiff(oldStart, value);
        if (shift != 0) {
          _end = DateTime(
            oldEnd.year,
            oldEnd.month,
            oldEnd.day + shift,
            oldEnd.hour,
            oldEnd.minute,
          );
        }
      }
    }
    _dateError = DateTimeError.none;
    notifyListeners();
  }
  void setEnd(DateTime? value) {
    final oldEnd = _end;
    if (value == null) {
      _end = null;
      _endHasTime = false;
    } else if (oldEnd == null) {
      _end = DateTime(value.year, value.month, value.day);
      _endHasTime = false;
    } else {
      _end = value;
    }
    _dateError = DateTimeError.none;
    notifyListeners();
  }
  void setStartTime(DateTime? value) {
    final s = _start;
    if (s == null) return;
    if (value == null) {
      _startHasTime = false;
      _start = DateTime(s.year, s.month, s.day);
    } else {
      _startHasTime = true;
      _start = value;
    }
    _dateError = DateTimeError.none;
    notifyListeners();
  }
  void setEndTime(DateTime? value) {
    final e = _end;
    if (e == null) return;
    if (value == null) {
      _endHasTime = false;
      _end = DateTime(e.year, e.month, e.day);
    } else {
      _endHasTime = true;
      _end = value;
    }
    _dateError = DateTimeError.none;
    notifyListeners();
  }
  void setDateError(DateTimeError error) {
    _dateError = error;
    notifyListeners();
  }
  TaskModel buildTask() {
    final desc = description.text.trim();
     return TaskModel(
      id: original?.id,
      createdAt: original?.createdAt,
      title: title.text.trim(),
      description: desc.isEmpty ? null : desc,
      startAt: _start,
      endAt: _end,
      startHasTime: _startHasTime,
      endHasTime: _endHasTime,
      priority: _priority,
      category: _category,
      subtasks: _subtasks,
      status: _subtasks.resolveStatus(original?.status ?? TaskStatus.pending),
    );
  }

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    subtaskInput.dispose();
    super.dispose();
  }
}
