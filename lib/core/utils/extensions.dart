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
        TaskPriority.medium => p.amber,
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

extension RelativeDateLabel on DateTime {
 String relativeDate(String Function(DateTime) fallback) {
    final now = DateTime.now();
final today = DateTime.utc(now.year, now.month, now.day);
    final thisDay = DateTime.utc(year, month, day);

    return switch (thisDay.difference(today).inDays) {
      0 => 'Today',
      1 => 'Tomorrow',
      _ => fallback(this),
    };
  }
}

extension TaskFormatting on TaskModel {
  String get dateLine {
    String full(DateTime d) => d.relativeDate(AppFormats.date.format);
    String short(DateTime d) => d.relativeDate(AppFormats.dayMonth.format);

    final s = startAt;
    final e = endAt;

    if (s == null && e == null) return 'No date';
    if (s == null) return 'Due ${full(e!)}';
    if (e == null) return full(s);

    return DateUtils.isSameDay(s, e) ? full(s) : '${short(s)} → ${full(e)}';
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