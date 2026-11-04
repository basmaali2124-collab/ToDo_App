import 'package:to_do_app/core/models/task_model.dart';

enum DateBucket { overdue, today, tomorrow, upcoming, earlier, noDate }

extension DateBucketX on DateBucket {
  String get label => switch (this) {
        DateBucket.overdue => 'Overdue',
        DateBucket.today => 'Today',
        DateBucket.tomorrow => 'Tomorrow',
        DateBucket.upcoming => 'Upcoming',
        DateBucket.earlier => 'Earlier',
        DateBucket.noDate => 'No date',
      };
}

DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

DateTime? taskDate(TaskModel t) => t.startAt ?? t.endAt;

DateBucket bucketOf(TaskModel t, DateTime now) {
  final start = t.startAt;
  final end = t.endAt;
  if (start == null && end == null) return DateBucket.noDate;

  final today = _day(now);
  final first = _day((start ?? end)!);
  final last = _day((end ?? start)!);

 if (!first.isAfter(today) && !last.isBefore(today)) return DateBucket.today;

  final diff = first.difference(today).inDays;
  if (diff == 1) return DateBucket.tomorrow;
  if (diff > 1) return DateBucket.upcoming;

  return t.isCompleted ? DateBucket.earlier : DateBucket.overdue;
}