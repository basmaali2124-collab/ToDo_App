import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/constants/app_layout.dart';
import 'package:to_do_app/core/utils/extensions.dart';
import 'package:to_do_app/core/widgets/app_snack_bar.dart';
import 'package:to_do_app/features/home/logic/home_cubit.dart';
import 'package:to_do_app/features/home/logic/home_state.dart';
import 'package:to_do_app/features/home/presentation/widgets/active_filters.dart';
import 'package:to_do_app/features/home/presentation/widgets/empty_state.dart';
import 'package:to_do_app/features/home/presentation/widgets/error_state.dart';
import 'package:to_do_app/features/home/presentation/widgets/grouped_tasks.dart';
import 'package:to_do_app/features/home/presentation/widgets/home_header.dart';
import 'package:to_do_app/features/home/presentation/widgets/status_filter.dart';
import 'package:to_do_app/features/home/presentation/widgets/task_search_field.dart';
import 'package:to_do_app/features/tasks/logic/tasks_cubit.dart';
import 'package:to_do_app/features/tasks/logic/tasks_state.dart';
import 'package:to_do_app/features/tasks/presentation/task_form.dart';
import 'package:to_do_app/features/voice/presentation/mic_button.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<TasksCubit, TasksState>(
      listenWhen: (prev, curr) =>
          curr is TasksLoaded &&
          curr.message != null &&
          (prev is! TasksLoaded || !identical(prev.message, curr.message)),
      listener: (context, state) {
        final message = (state as TasksLoaded).message!;
        showAppSnackBar(context, message.text, isError: message.isError);
      },
      child: Scaffold(
        body: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppLayout.homeMaxWidth),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppLayout.pagePadding,
                  40,
                  AppLayout.pagePadding,
                  110,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide =
                        constraints.maxWidth >= AppLayout.homeWideHeader;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HomeHeader(
                          trailing: isWide ? const _SearchField() : null,
                        ),
                        const SizedBox(height: 12),
                        BlocBuilder<TasksCubit, TasksState>(
                          builder: (context, state) => switch (state) {
                            TasksInitial() || TasksLoading() => const Padding(
                                padding: EdgeInsets.only(top: 80),
                                child:
                                    Center(child: CircularProgressIndicator()),
                              ),
                            TasksFailure(:final message) =>
                              ErrorState(message: message),
                            TasksLoaded loaded => _TasksSection(
                                loaded: loaded,
                                showSearch: !isWide,
                              ),
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        floatingActionButton: const VoiceMicButton(),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, home) => TaskSearchField(query: home.query),
    );
  }
}

class _TasksSection extends StatelessWidget {
  const _TasksSection({required this.loaded, required this.showSearch});

  final TasksLoaded loaded;
  final bool showSearch;

  @override
  Widget build(BuildContext context) {
    return BlocListener<TasksCubit, TasksState>(
      listenWhen: (_, curr) => curr is TasksLoaded,
      listener: (context, state) => context
          .read<HomeCubit>()
          .syncCategory((state as TasksLoaded).tasks),
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, home) {
          final filtered = home.apply(loaded.tasks);
          final content = emptyContentFor(home, loaded.total);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              if (showSearch) ...[
                TaskSearchField(query: home.query),
                const SizedBox(height: 14),
              ],
              StatusFilter(home: home),
              const SizedBox(height: 12),
              ActiveFilters(home: home),
              const SizedBox(height: 4),
             if (filtered.isEmpty)
  EmptyState(title: content.title, subtitle: content.subtitle)
else
  GroupedTasks(home: home, tasks: filtered), ],
          );
        },
      ),
    );
  }
}