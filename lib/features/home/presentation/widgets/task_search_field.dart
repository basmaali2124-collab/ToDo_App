import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/features/home/logic/home_cubit.dart';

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

    return TextField(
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
    );
  }
}