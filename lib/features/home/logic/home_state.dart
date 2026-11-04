import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/utils/date_bucket.dart';

const _unset = Object();

class HomeState {
  final TaskStatus? status;
  final Set<TaskCategory> categories;
  final TaskPriority? priority;
  final String query;
  final bool sortByPriority;

  const HomeState({
    this.status,
    this.categories = const {},
    this.priority,
    this.query = '',
    this.sortByPriority = false,
  });

  bool get isSearching => query.trim().isNotEmpty;

  bool get hasMenuFilters => categories.isNotEmpty || priority != null;

  List<TaskModel> apply(List<TaskModel> tasks) {
    final q = query.trim().toLowerCase();
    final result = tasks.where((t) {
      if (status != null && t.status != status) return false;
      if (categories.isNotEmpty && !categories.contains(t.category)) {
        return false;
      }
      if (priority != null && t.priority != priority) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          (t.description?.toLowerCase().contains(q) ?? false);
    }).toList();

    if (sortByPriority) {
      result.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    }
    return result;
  }

  List<TaskCategory> categoriesIn(List<TaskModel> tasks) => [
        for (final c in TaskCategory.values)
          if (tasks.any((t) => t.category == c)) c,
      ];

  Map<TaskCategory, List<TaskModel>> groupByCategory(List<TaskModel> tasks) => {
        for (final c in TaskCategory.values)
          if (tasks.any((t) => t.category == c))
            c: tasks.where((t) => t.category == c).toList(),
      };

  Map<DateBucket, List<TaskModel>> groupByDate(List<TaskModel> tasks) {
    final now = DateTime.now();
    final map = {for (final b in DateBucket.values) b: <TaskModel>[]};

    for (final t in tasks) {
      map[bucketOf(t, now)]!.add(t);
    }

    if (!sortByPriority) {
      for (final list in map.values) {
        list.sort((a, b) {
          final da = taskDate(a), db = taskDate(b);
          if (da == null || db == null) return 0;
          return da.compareTo(db);
        });
      }
    }

    map.removeWhere((_, list) => list.isEmpty);
    return map;
  }

  HomeState copyWith({
    Object? status = _unset,
    Set<TaskCategory>? categories,
    Object? priority = _unset,
    String? query,
    bool? sortByPriority,
  }) =>
      HomeState(
        status: identical(status, _unset) ? this.status : status as TaskStatus?,
        categories: categories ?? this.categories,
        priority: identical(priority, _unset)
            ? this.priority
            : priority as TaskPriority?,
        query: query ?? this.query,
        sortByPriority: sortByPriority ?? this.sortByPriority,
      );
}