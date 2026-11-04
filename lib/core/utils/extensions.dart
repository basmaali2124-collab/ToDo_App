import 'package:flutter/material.dart';
import 'package:to_do_app/core/models/task_model.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/core/utils/formats.dart';

extension NavigatorExtension on BuildContext {
  void toView(Widget view) =>
      Navigator.push(this, MaterialPageRoute(builder: (_) => view));
}

extension EnumLabel on Enum {
  String get label => name[0].toUpperCase() + name.substring(1);
}

extension TaskPriorityStyle on TaskPriority {
  Color colorOf(AppPalette p) => switch (this) {
        TaskPriority.high => p.danger,
        TaskPriority.medium => p.upcoming,
        TaskPriority.low => p.taskCompleted,
      };
}

extension CategoryStyle on TaskCategory {
  IconData get icon => switch (this) {
        TaskCategory.work => Icons.work_outline_rounded,
        TaskCategory.personal => Icons.person_outline_rounded,
        TaskCategory.health => Icons.favorite_border_rounded,
        TaskCategory.home => Icons.home_outlined,
        TaskCategory.shopping => Icons.shopping_bag_outlined,
        TaskCategory.others => Icons.label_outline_rounded,
      };
}

extension TaskFormatting on TaskModel {
  String get dateLine {
    final s = startAt;
    final e = endAt;

    if (s == null && e == null) return 'No date';
    if (s == null) return 'Due ${AppFormats.date.format(e!)}';
    if (e == null) return AppFormats.date.format(s);

    return DateUtils.isSameDay(s, e)
        ? AppFormats.date.format(s)
        : '${AppFormats.dayMonth.format(s)} → ${AppFormats.date.format(e)}';
  }

  String? get timeLine {
    final s = (startAt != null && startHasTime) ? startAt : null;
    final e = (endAt != null && endHasTime) ? endAt : null;

    if (s != null && e != null) {
      return '${AppFormats.time.format(s)} - ${AppFormats.time.format(e)}';
    }
    if (s != null) return AppFormats.time.format(s);
    if (e != null) {
      final t = AppFormats.time.format(e);
     return startAt == null ? t : 'Ends $t';
    }
    return null;
  }
}

extension DateTimeCombine on DateTime {
  DateTime withTime(DateTime time) =>
      DateTime(year, month, day, time.hour, time.minute);
}