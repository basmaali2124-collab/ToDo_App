enum TimeStatus { completed, upcoming, ongoing, ended, notSet }

abstract class TaskTiming {
  static DateTime? effectiveStart(DateTime? startAt, bool startHasTime) {
    if (startAt == null) return null;

    return startHasTime
        ? startAt
        : DateTime(startAt.year, startAt.month, startAt.day);
  }

  static DateTime? effectiveEnd(DateTime? endAt, bool endHasTime) {
    if (endAt == null) return null;

    return endHasTime
        ? endAt
        : DateTime(endAt.year, endAt.month, endAt.day, 23, 59, 59);
  }

  static TimeStatus status({
    required DateTime? startAt,
    required DateTime? endAt,
    required bool startHasTime,
    required bool endHasTime,
    required bool isCompleted,
    DateTime? now,
  }) {
    if (isCompleted) return TimeStatus.completed;

    final start = effectiveStart(startAt, startHasTime);
    final end = effectiveEnd(endAt, endHasTime);

    if (start == null && end == null) return TimeStatus.notSet;

    final current = now ?? DateTime.now();

    if (end != null && current.isAfter(end)) return TimeStatus.ended;

    if (start != null && current.isBefore(start)) return TimeStatus.upcoming;

    return TimeStatus.ongoing;
  }

  static String formatDuration(Duration d) {
    if (d.isNegative) return '0m';
    if (d.inDays > 0) return '${d.inDays}d ${d.inHours % 24}h';
    return '${d.inHours}h ${d.inMinutes % 60}m';
  }
}