import 'package:flutter/material.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/features/home/logic/home_state.dart';

class EmptyContent {
  final String title;
  final String subtitle;
  final bool showAddButton;

  const EmptyContent({
    required this.title,
    required this.subtitle,
    this.showAddButton = false,
  });
}

EmptyContent emptyContentFor(HomeState home, int total) {
  if (total == 0) {
    return const EmptyContent(
      title: 'Nothing on your list yet',
      subtitle:
          'Enjoy your free time or capture a new item to keep your mind clear.',
      showAddButton: true,
    );
  }
  if (home.isSearching) {
    return const EmptyContent(
      title: 'No results found',
      subtitle: 'Try a different keyword or change the filter.',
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
  final VoidCallback? onAddPressed;

  const EmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.onAddPressed,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: c.greenSoft.withValues(alpha: 0.5),
              child: Icon(
                Icons.auto_awesome_outlined,
                size: 56,
                color: c.green,
              ),
            ),
            const SizedBox(height: 28),
            Text(title, textAlign: TextAlign.center, style: textTheme.titleLarge),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(color: c.textSecondary),
              ),
            ),
            if (onAddPressed != null) ...[
              const SizedBox(height: 28),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 56),
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  backgroundColor: c.greenSoft,
                  foregroundColor: c.textMain,
                ),
                onPressed: onAddPressed,
                icon: const Icon(Icons.add),
                label: const Text('Add Your First Task'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}