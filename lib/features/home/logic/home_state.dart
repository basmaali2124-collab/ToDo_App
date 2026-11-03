import 'package:to_do_app/core/models/task_model.dart';

const _unset = Object();

class HomeState {
  final TaskStatus? status;
  final TaskCategory? category;
  final String query;
  final bool sortByPriority;

  const HomeState({
    this.status,
    this.category,
    this.query = '',
    this.sortByPriority = false,
  });

  bool get isSearching => query.trim().isNotEmpty;

  List<TaskModel> apply(List<TaskModel> tasks) {
    final q = query.trim().toLowerCase();
    final result = tasks.where((t) {
      if (status != null && t.status != status) return false;
      if (category != null && t.category != category) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          (t.description?.toLowerCase().contains(q) ?? false);
    }).toList();

    if (sortByPriority) {
      result.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    }
    return result;
  }

  Map<TaskCategory, List<TaskModel>> groupByCategory(List<TaskModel> tasks) => {
        for (final c in TaskCategory.values)
          if (tasks.any((t) => t.category == c))
            c: tasks.where((t) => t.category == c).toList(),
      };

  HomeState copyWith({
    Object? status = _unset,
    Object? category = _unset,
    String? query,
    bool? sortByPriority,
  }) =>
      HomeState(
        status: identical(status, _unset) ? this.status : status as TaskStatus?,
        category: identical(category, _unset)
            ? this.category
            : category as TaskCategory?,
        query: query ?? this.query,
        sortByPriority: sortByPriority ?? this.sortByPriority,
      );
}