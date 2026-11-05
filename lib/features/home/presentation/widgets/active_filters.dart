import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/features/home/logic/home_cubit.dart';
import 'package:to_do_app/features/home/logic/home_state.dart';
import 'package:to_do_app/core/utils/extensions.dart';
class ActiveFilters extends StatelessWidget {
  const ActiveFilters({super.key, required this.home});

  final HomeState home;

  @override
  Widget build(BuildContext context) {
    if (!home.hasMenuFilters) return const SizedBox.shrink();

    final c = context.colors;
    final cubit = context.read<HomeCubit>();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final cat in home.categories)
            _RemovableChip(
              icon: cat.icon,
              label: cat.label,
              main: c.blue,
              soft: c.blueSoft,
              onRemove: () => cubit.toggleCategory(cat),
            ),
          if (home.priority != null)
            _RemovableChip(
              icon: Icons.flag_rounded,
              label: home.priority!.label,
              main: c.blue, 
              soft: c.blueSoft,
              onRemove: () => cubit.setPriority(null),
            ),
        ],
      ),
    );
  }
}

class _RemovableChip extends StatelessWidget {
  const _RemovableChip({
    required this.icon,
    required this.label,
    required this.main,
    required this.soft,
    required this.onRemove,
  });

  final IconData icon;
  final String label;
  final Color main;
  final Color soft;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: soft,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onRemove,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 7, 10, 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: main),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: main,
                    ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.close_rounded, size: 16, color: main),
            ],
          ),
        ),
      ),
    );
  }
}