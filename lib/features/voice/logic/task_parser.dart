import 'dart:convert';
import 'package:to_do_app/core/models/task_model.dart';

typedef _Clock = ({int hour, int minute});
typedef _End = ({DateTime value, bool hasTime});

abstract class TaskParser {
  static const _maxSubtasks = 8;

  static const _priorities = {
    'high': TaskPriority.high,
    'عالية': TaskPriority.high,
    'عالي': TaskPriority.high,
    'مهم': TaskPriority.high,
    'عاجل': TaskPriority.high,
    'medium': TaskPriority.medium,
    'متوسطة': TaskPriority.medium,
    'متوسط': TaskPriority.medium,
  };

  static List<TaskModel> parse(
    String reply, {
    required String fallbackTitle,
  }) {
    final start = reply.indexOf('{');
    final end = reply.lastIndexOf('}');

    if (start == -1 || end <= start) {
      throw FormatException('No JSON object in reply: $reply');
    }

    final json =
        jsonDecode(reply.substring(start, end + 1)) as Map<String, dynamic>;

    final raw = json['tasks'];

    final items = raw is List
        ? raw.whereType<Map<String, dynamic>>().toList()
        : [json];

    return items
        .map(
          (item) => _parseOne(
            item,
            fallbackTitle: items.length == 1 ? fallbackTitle : null,
          ),
        )
        .whereType<TaskModel>()
        .toList();
  }

  static TaskModel? _parseOne(
    Map<String, dynamic> json, {
    String? fallbackTitle,
  }) {
    final title = _clean(json['title']) ?? fallbackTitle;
    if (title == null) return null;

    final date = _date(json['date']);
    final time = _time(json['time']);

    final startAt = _resolveStart(date, time);
    final end = _parseEnd(json, startAt);

    final description = _clean(json['description']);

    return TaskModel(
      title: title,
      description: description?.toLowerCase() == title.toLowerCase()
          ? null
          : description,
      startAt: startAt,
      startHasTime: time != null,
      endAt: end?.value,
      endHasTime: end?.hasTime ?? true,
      priority:
          _priorities[_clean(json['priority'])?.toLowerCase()] ??
              TaskPriority.low,
      category: enumByName(
        TaskCategory.values,
        _clean(json['category'])?.toLowerCase(),
        TaskCategory.others,
      ),
      subtasks: _parseSubtasks(json['subtasks'], title),
    );
  }

  static DateTime? _resolveStart(DateTime? date, _Clock? time) {
    if (date == null && time == null) return null;

    final now = DateTime.now();
    final day = date ?? DateTime(now.year, now.month, now.day);

    return DateTime(
      day.year,
      day.month,
      day.day,
      time?.hour ?? 0,
      time?.minute ?? 0,
    );
  }

  static _End? _parseEnd(Map<String, dynamic> json, DateTime? start) {
    final endDate = _date(json['end_date']);
    final endTime = _time(json['end_time']);

    if (endDate == null && endTime == null) return null;

    final day = endDate ??
        (start == null ? null : DateTime(start.year, start.month, start.day));
    if (day == null) return null;

     if (endTime == null) {
      return (
        value: DateTime(day.year, day.month, day.day, 23, 59),
        hasTime: false,
      );
    }

    var end = DateTime(
      day.year,
      day.month,
      day.day,
      endTime.hour,
      endTime.minute,
    );

    if (start != null && endDate == null && end.isBefore(start)) {
      end = end.add(const Duration(days: 1));
    }

    return (value: end, hasTime: true);
  }

  static List<SubTask> _parseSubtasks(Object? raw, String title) {
    if (raw is! List) return const [];

    final seen = <String>{};
    final result = <SubTask>[];

    for (final item in raw) {
      final text = _clean(item);

      if (text == null || !seen.add(text.toLowerCase())) continue;

      result.add(SubTask(title: text));

      if (result.length == _maxSubtasks) break;
    }

    final repeatsTitle = result.length == 1 &&
        result.first.title.toLowerCase() == title.toLowerCase();

    return repeatsTitle ? const [] : result;
  }

  static String? _clean(Object? v) {
    final s = v?.toString().trim();

    return (s == null || s.isEmpty || s.toLowerCase() == 'null') ? null : s;
  }

  static DateTime? _date(Object? v) {
    final m = RegExp(
      r'^(\d{4})-(\d{1,2})-(\d{1,2})',
    ).firstMatch(_clean(v) ?? '');

    if (m == null) return null;

    final y = int.parse(m[1]!);
    final mo = int.parse(m[2]!);
    final d = int.parse(m[3]!);

    if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;

    final dt = DateTime(y, mo, d);

    return dt.month == mo && dt.day == d ? dt : null;
  }

  static _Clock? _time(Object? v) {
    final m = RegExp(
      r'^(\d{1,2}):(\d{2})',
    ).firstMatch(_clean(v) ?? '');

    if (m == null) return null;

    final h = int.parse(m[1]!);
    final mi = int.parse(m[2]!);

    return (h > 23 || mi > 59) ? null : (hour: h, minute: mi);
  }
}