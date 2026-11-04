import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/core/widgets/circle_icon_button.dart';
import 'package:to_do_app/features/home/logic/home_cubit.dart';
import 'package:to_do_app/features/home/presentation/widgets/filter_sheet.dart';

class _FilterButton extends StatelessWidget {
  const _FilterButton();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final active = context.select<HomeCubit, bool>(
      (cubit) => cubit.state.hasMenuFilters || cubit.state.sortByPriority,
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleIconButton(
          icon: Icons.tune_rounded,
          onPressed: () => FilterSheet.show(context),
        ),
        if (active)
          Positioned(
            top: 2,
            right: 2,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: c.pink,
                shape: BoxShape.circle,
                border: Border.all(color: c.surface, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class TaskSearchField extends StatefulWidget {
  final String query;

  const TaskSearchField({super.key, required this.query});

  @override
  State<TaskSearchField> createState() => _TaskSearchFieldState();
}

class _TaskSearchFieldState extends State<TaskSearchField> {
  late final _controller = TextEditingController(text: widget.query);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            onChanged: cubit.setQuery,
            decoration: InputDecoration(
              hintText: 'Search tasks',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: widget.query.trim().isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _controller.clear();
                        cubit.setQuery('');
                      },
                    ),
            ),
          ),
        ),
        SizedBox(width: 8),
        const _FilterButton(),
      ],
    );
  }
}
