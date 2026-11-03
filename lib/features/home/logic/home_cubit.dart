import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/features/home/logic/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeState());

  void setStatus(TaskStatus? status) => emit(state.copyWith(status: status));

  void setCategory(TaskCategory? category) =>
      emit(state.copyWith(category: category));

  void setQuery(String query) {
    if (query != state.query) emit(state.copyWith(query: query));
  }

  void toggleSortByPriority() =>
      emit(state.copyWith(sortByPriority: !state.sortByPriority));
}