import 'dart:convert';
import 'package:intl/intl.dart';

enum TaskStatus { pending, completed }

enum TaskPriority { low, medium, high }

enum TaskCategory { work, personal, health, home, shopping, others }

final _dbFormat = DateFormat('yyyy-MM-dd-HH:mm');
final _dateOnlyFormat = DateFormat('yyyy-MM-dd');

String _encode(DateTime d, bool hasTime) =>
    hasTime ? _dbFormat.format(d) : _dateOnlyFormat.format(d);

({DateTime value, bool hasTime}) _decode(String s, {required bool isEnd}) {
  if (s.length <= 10) {
    final d = _dateOnlyFormat.parse(s);
    return (
      value: isEnd
          ? DateTime(d.year, d.month, d.day, 23, 59)
          : DateTime(d.year, d.month, d.day),
      hasTime: false,
    );
  }
  return (value: _dbFormat.parse(s), hasTime: true);
}

T enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

class SubTask {
  final String title;
  final bool isCompleted;

  const SubTask({required this.title, this.isCompleted = false});

  factory SubTask.fromMap(Map<String, dynamic> map) => SubTask(
        title: map['title'] as String,
        isCompleted: map['isCompleted'] as bool? ?? false,
      );

  Map<String, dynamic> toMap() => {'title': title, 'isCompleted': isCompleted};

  SubTask toggled() => SubTask(title: title, isCompleted: !isCompleted);
}

extension SubTaskListStatus on List<SubTask> {
  TaskStatus resolveStatus(TaskStatus current) {
    if (isEmpty) return current;
    return every((s) => s.isCompleted)
        ? TaskStatus.completed
        : TaskStatus.pending;
  }
}

class TaskModel {
  final int? id;
  final String title;
  final String? description;
  final DateTime? startAt;
  final DateTime? endAt;
  final bool startHasTime;
  final bool endHasTime;
  final DateTime? createdAt;
  final TaskStatus status;
  final TaskPriority priority;
  final TaskCategory category;
  final List<SubTask> subtasks;

  const TaskModel({
    this.id,
    required this.title,
    this.description,
    this.startAt,
    this.endAt,
    this.startHasTime = true,
    this.endHasTime = true,
    this.createdAt,
    this.status = TaskStatus.pending,
    this.priority = TaskPriority.low,
    this.category = TaskCategory.others,
    this.subtasks = const [],
  });

  bool get isCompleted => status == TaskStatus.completed;
  bool get hasDescription => description?.trim().isNotEmpty ?? false;
  int get doneSubtasks => subtasks.where((s) => s.isCompleted).length;

  TaskModel copyWith({
    int? id,
    DateTime? startAt,
    DateTime? endAt,
    bool? startHasTime,
    bool? endHasTime,
    DateTime? createdAt,
    TaskStatus? status,
    List<SubTask>? subtasks,
  }) =>
      TaskModel(
        id: id ?? this.id,
        title: title,
        description: description,
        startAt: startAt ?? this.startAt,
        endAt: endAt ?? this.endAt,
        startHasTime: startHasTime ?? this.startHasTime,
        endHasTime: endHasTime ?? this.endHasTime,
        createdAt: createdAt ?? this.createdAt,
        status: status ?? this.status,
        priority: priority,
        category: category,
        subtasks: subtasks ?? this.subtasks,
      );

  factory TaskModel.fromMap(Map<String, Object?> map) {
    final created = map['createdAt'] as String?;
    final start = map['startAt'] as String?;
    final end = map['endAt'] as String?;
    final s = start == null ? null : _decode(start, isEnd: false);
    final e = end == null ? null : _decode(end, isEnd: true);

    return TaskModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      startAt: s?.value,
      endAt: e?.value,
      startHasTime: s?.hasTime ?? true,
      endHasTime: e?.hasTime ?? true,
      createdAt: created == null ? null : _dbFormat.parse(created),
      status: enumByName(TaskStatus.values, map['status'], TaskStatus.pending),
      priority:
          enumByName(TaskPriority.values, map['priority'], TaskPriority.low),
      category:
          enumByName(TaskCategory.values, map['category'], TaskCategory.others),
      subtasks: _decodeSubtasks(map['subtasks']),
    );
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'description': description,
        'startAt': startAt == null ? null : _encode(startAt!, startHasTime),
        'endAt': endAt == null ? null : _encode(endAt!, endHasTime),
        if (createdAt != null) 'createdAt': _dbFormat.format(createdAt!),
        'status': status.name,
        'priority': priority.name,
        'category': category.name,
        'subtasks': jsonEncode(subtasks.map((e) => e.toMap()).toList()),
      };

  static List<SubTask> _decodeSubtasks(Object? raw) {
    if (raw is! String || raw.isEmpty) return const [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => SubTask.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }
}