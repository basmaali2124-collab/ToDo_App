import 'package:date_field/date_field.dart';
import 'package:flutter/material.dart';
import 'package:to_do_app/core/constants/app_layout.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/core/utils/extensions.dart';
import 'package:to_do_app/core/utils/formats.dart';

class DateTimeRow extends StatelessWidget {
  final DateTime value;
  final bool hasTime;
  final String? dateError;
  final String? timeError;

  final ValueChanged<DateTime?> onChanged;
  final ValueChanged<DateTime?> onTimeChanged;

  const DateTimeRow({
    super.key,
    required this.value,
    required this.hasTime,
    required this.onChanged,
    required this.onTimeChanged,
    this.dateError,
    this.timeError,
  });

  InputDecoration _decoration(
    BuildContext context, {
    required IconData icon,
    required String? error,
  }) {
    final c = context.colors;
    final hasError = error != null;

    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
      prefixIcon: Icon(
        icon,
        size: 18,
        color: hasError ? c.danger : c.blue,
      ),
      prefixIconConstraints: const BoxConstraints(
        minWidth: 40,
        minHeight: 40,
      ),
      errorText: error,
      errorMaxLines: 2,
    );
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked == null) return;

    onTimeChanged(
      DateTime(value.year, value.month, value.day, picked.hour, picked.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateField = _LabeledField(
      label: 'Date',
      child: DateTimeFormField(
        key: ValueKey('date-$value'),
        initialValue: value,
        mode: DateTimeFieldPickerMode.date,
        dateFormat: AppFormats.date,
        canClear: true,
        decoration: _decoration(
          context,
          icon: Icons.calendar_today_rounded,
          error: dateError,
        ),
        onChanged: (v) {
          if (v == null) {
            onChanged(null);
          } else {
            onChanged(v.withTime(value));
          }
        },
      ),
    );

    final timeField = _LabeledField(
      label: 'Time',
      child: hasTime
          ? DateTimeFormField(
              key: ValueKey('time-$value-$hasTime'),
              initialValue: value,
              mode: DateTimeFieldPickerMode.time,
              dateFormat: AppFormats.time,
              canClear: true,
              decoration: _decoration(
                context,
                icon: Icons.access_time_rounded,
                error: timeError,
              ),
              onChanged: (v) {
                onTimeChanged(
                  v == null ? null : value.withTime(v),
                );
              },
            )
          : SizedBox(
              height: 48,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _pickTime(context),
                child: const Row(
                  children: [
                    Icon(Icons.add_rounded, size: 18),
                    Text('Add time'),
                  ],
                ),
              ),
            ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AppLayout.stackFields) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              dateField,
              const SizedBox(height: 12),
              timeField,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 11, child: dateField),
            const SizedBox(width: 12),
            Expanded(flex: 10, child: timeField),
          ],
        );
      },
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const _LabeledField({
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}