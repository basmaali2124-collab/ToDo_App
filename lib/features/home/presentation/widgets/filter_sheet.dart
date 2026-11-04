import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/core/utils/extensions.dart';
import 'package:to_do_app/core/widgets/circle_icon_button.dart';
import 'package:to_do_app/features/home/logic/home_cubit.dart';
import 'package:to_do_app/features/home/logic/home_state.dart';
import 'package:to_do_app/features/tasks/logic/tasks_cubit.dart';
import 'package:to_do_app/features/tasks/logic/tasks_state.dart';

class FilterSheet extends StatelessWidget {
  const FilterSheet({super.key});

  static Future<void> show(BuildContext context) {
    final homeCubit = context.read<HomeCubit>();
    final tasksCubit = context.read<TasksCubit>();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: homeCubit),
          BlocProvider.value(value: tasksCubit),
        ],
        child: const FilterSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final textTheme = Theme.of(context).textTheme;
    final c = context.colors;

    final tasksState = context.watch<TasksCubit>().state;
    final tasks =
        tasksState is TasksLoaded ? tasksState.tasks : const <TaskModel>[];

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: c.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, home) {
              final categories = home.categoriesIn(tasks);
              final count = home.apply(tasks).length;
              final activeCount = home.categories.length +
                  (home.priority != null ? 1 : 0) +
                  (home.sortByPriority ? 1 : 0);
              final hasFilters = activeCount > 0;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: c.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Row(
                      children: [
                        const SizedBox(width: 40),
                        Expanded(
                          child: Text(
                            'Filter',
                            textAlign: TextAlign.center,
                            style: textTheme.titleLarge,
                          ),
                        ),
                        CircleIconButton(
                          icon: Icons.close_rounded,
                          size: 40,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),

                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      children: [
                        _Card(
                          children: [
                            _SwitchRow(
                              icon: Icons.swap_vert_rounded,
                              label: 'Sort by priority',
                              value: home.sortByPriority,
                              onChanged: (_) => cubit.toggleSortByPriority(),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        _Card(
                          title: 'Priority',
                          titleIcon: Icons.flag_outlined,
                          children: [
                            for (final p in TaskPriority.values.reversed)
                              _OptionRow(
                                icon: Icons.flag_rounded,
                                label: p.label,
                                count:
                                    tasks.where((t) => t.priority == p).length,
                                isSelected: home.priority == p,
                                onTap: () => cubit.setPriority(
                                  home.priority == p ? null : p,
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        _Card(
                          title: 'Category',
                          titleIcon: Icons.category_outlined,
                          children: [
                            if (categories.isEmpty)
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  'No tasks yet. Categories will show up here '
                                  'once you add some.',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                              )
                            else
                              for (final cat in categories)
                                _OptionRow(
                                  icon: cat.icon,
                                  label: cat.label,
                                  count: tasks
                                      .where((t) => t.category == cat)
                                      .length,
                                  isSelected: home.categories.contains(cat),
                                  onTap: () => cubit.toggleCategory(cat),
                                ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 52),
                              shape: const StadiumBorder(),
                              backgroundColor: c.surface,
                              foregroundColor: c.textMain,
                              side: BorderSide.none,
                            ),
                            onPressed:
                                hasFilters ? cubit.clearMenuFilters : null,
                            child: Text(
                              hasFilters
                                  ? 'Clear all ($activeCount)'
                                  : 'Clear all',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 52),
                              shape: const StadiumBorder(),
                              elevation: 0,
                              backgroundColor: c.textMain,
                              foregroundColor: c.background,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(
                              count == 1 ? 'Show 1 task' : 'Show $count tasks',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children, this.title, this.titleIcon});

  final List<Widget> children;
  final String? title;
  final IconData? titleIcon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  if (titleIcon != null) ...[
                    Icon(titleIcon, size: 20, color: c.textSecondary),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    title!,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: c.textMain,
                    ),
                  ),
                ],
              ),
            ),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0 || title != null)
              Divider(height: 1, thickness: 1, indent: 16, color: c.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: c.textMain,
                  ),
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.icon,
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: c.background,
              child: Icon(icon, size: 16, color: c.textSecondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: c.textMain,
                ),
              ),
            ),
            Text(
              '$count',
              style: textTheme.bodySmall?.copyWith(color: c.textSecondary),
            ),
            const SizedBox(width: 12),
            _CheckBox(isSelected: isSelected),
          ],
        ),
      ),
    );
  }
}

class _CheckBox extends StatelessWidget {
  const _CheckBox({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isSelected ? c.textMain : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: isSelected ? c.textMain : c.border,
          width: 1.5,
        ),
      ),
      child: isSelected
          ? Icon(Icons.check_rounded, size: 16, color: c.background)
          : null,
    );
  }
}