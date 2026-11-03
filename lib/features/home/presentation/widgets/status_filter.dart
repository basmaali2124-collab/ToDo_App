import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/utils/extensions.dart';
import 'package:to_do_app/features/home/logic/home_cubit.dart';
import 'package:to_do_app/features/home/logic/home_state.dart';
import 'package:to_do_app/features/home/presentation/widgets/filter_chip_button.dart';

class StatusFilter extends StatelessWidget {
  const StatusFilter({super.key, required this.home});

  final HomeState home;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          FilterChipButton(
            label: 'Priority',
            icon: Icons.filter_list_rounded,
            isSelected: home.sortByPriority,
            filterType: FilterType.priority,
            onPressed: cubit.toggleSortByPriority,
          ),
          for (final status in <TaskStatus?>[null, ...TaskStatus.values])
            FilterChipButton(
              label: status?.label ?? 'All',
              isSelected: home.status == status,
              filterType: FilterType.status,
              onPressed: () => cubit.setStatus(status),
            ),
        ],
      ),
    );
  }
}