import 'package:flutter/material.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/features/home/logic/home_state.dart';

class EmptyContent {
  final String title;
  final String subtitle;

  const EmptyContent({required this.title, required this.subtitle});
}

EmptyContent emptyContentFor(HomeState home, int total) {
  if (total == 0) {
    return const EmptyContent(
      title: 'Nothing on your list yet',
      subtitle: 'Enjoy your free time, or add a task whenever you are ready.',
    );
  }
  if (home.isSearching) {
    return const EmptyContent(
      title: 'No results found',
      subtitle: 'Try a different keyword or change the filter.',
    );
  }
  if (home.hasMenuFilters) {
    return const EmptyContent(
      title: 'No matching tasks',
      subtitle: 'Try a different category or priority.',
    );
  }
  return switch (home.status) {
    TaskStatus.pending => const EmptyContent(
        title: 'No pending tasks',
        subtitle: 'Everything is done. Nice work!',
      ),
    TaskStatus.completed => const EmptyContent(
        title: 'No completed tasks yet',
        subtitle: 'Finish a task and it will show up here.',
      ),
    null => const EmptyContent(
        title: 'No results found',
        subtitle: 'There are no tasks in this category yet',
      ),
  };
}

class EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;

  const EmptyState({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 62),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: c.surface,
              child: Icon(
                Icons.auto_awesome_outlined,
                size: 56,
                color: c.textSecondary,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(color: c.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}