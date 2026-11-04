import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/constants/app_layout.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/core/theme/theme_cubit.dart';
import 'package:to_do_app/core/utils/extensions.dart';
import 'package:to_do_app/core/widgets/circle_icon_button.dart';
import 'package:to_do_app/features/home/logic/home_cubit.dart';
import 'package:to_do_app/features/home/presentation/widgets/filter_sheet.dart';
import 'package:to_do_app/features/tasks/presentation/task_form.dart';


class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, this.trailing});

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('My Tasks', style: textTheme.displayLarge),
        const SizedBox(height: 4),
        Text('A little progress every day', style: textTheme.bodySmall),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleIconButton(
              icon: context.isDark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              onPressed: () => context.read<ThemeCubit>().toggle(
                    Theme.of(context).brightness,
                  ),
            ),
            CircleIconButton(
               icon: Icons.add_rounded,
               onPressed: () => context.toView(const TaskForm()),
             ),
          ],
        ),
        const SizedBox(height: 20),
        if (trailing == null)
          titleBlock
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: titleBlock),
              const SizedBox(width: 24),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: SizedBox(
                  width: AppLayout.homeSearchWidth,
                  child: trailing,
                ),
              ),
            ],
          ),
      ],
    );
  }
}