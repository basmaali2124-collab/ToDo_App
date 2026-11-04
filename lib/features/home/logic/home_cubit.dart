import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/features/home/logic/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeState());

  void setStatus(TaskStatus? status) => emit(state.copyWith(status: status));

  void toggleCategory(TaskCategory category) {
    final next = {...state.categories};
    if (!next.remove(category)) next.add(category);
    emit(state.copyWith(categories: next));
  }

  /// اختيار أولوية بيقفل الترتيب حسب الأولوية
  void setPriority(TaskPriority? priority) => emit(
        state.copyWith(
          priority: priority,
          sortByPriority: priority != null ? false : state.sortByPriority,
        ),
      );

  void setQuery(String query) {
    if (query != state.query) emit(state.copyWith(query: query));
  }

  /// تفعيل الترتيب بيمسح اختيار الأولوية
  void toggleSortByPriority() {
    final enable = !state.sortByPriority;
    emit(
      state.copyWith(
        sortByPriority: enable,
        priority: enable ? null : state.priority,
      ),
    );
  }

  void clearMenuFilters() => emit(
        state.copyWith(
          categories: <TaskCategory>{},
          priority: null,
          sortByPriority: false,
        ),
      );

  void syncCategory(List<TaskModel> tasks) {
    final valid = state.categories
        .where((c) => tasks.any((t) => t.category == c))
        .toSet();
    if (valid.length != state.categories.length) {
      emit(state.copyWith(categories: valid));
    }
  }
}