import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/features/tasks/logic/tasks_cubit.dart';

class DeleteTask extends StatelessWidget {
  const DeleteTask({super.key});
 static Future<bool> confirmAndDelete(BuildContext context, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const DeleteTask(),
    );
    if (confirmed != true || !context.mounted) return false;
    await context.read<TasksCubit>().deleteTask(id);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return SimpleDialog(
      contentPadding: const EdgeInsets.all(16),
      children: [
        Center(
          child: CircleAvatar(
            radius: 28,
            backgroundColor: c.dangerSoft,
            child: Icon(
              Icons.delete_outline_rounded,
              color: c.danger,
              size: 30,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Delete this task?',
          textAlign: TextAlign.center,
          style: textTheme.displayLarge,
        ),
        const SizedBox(height: 12),
        Text(
          'This task will be permanently removed.',
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  backgroundColor: c.greenSoft,
                  foregroundColor: c.textMain,
                ),
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  backgroundColor: c.danger,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}