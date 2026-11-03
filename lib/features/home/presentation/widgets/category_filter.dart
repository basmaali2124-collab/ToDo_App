import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/utils/extensions.dart';
import 'package:to_do_app/features/home/logic/home_cubit.dart';
import 'package:to_do_app/features/home/presentation/widgets/filter_chip_button.dart';

class CategoryFilter extends StatelessWidget {
  const CategoryFilter({super.key, required this.selected});

  final TaskCategory? selected;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final category in <TaskCategory?>[null, ...TaskCategory.values])
            FilterChipButton(
              label: category?.label ?? 'All categories',
              isSelected: selected == category,
              filterType: FilterType.category,
              onPressed: () => cubit.setCategory(category),
            ),
        ],
      ),
    );
  }
}