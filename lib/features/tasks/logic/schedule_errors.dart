import 'package:to_do_app/core/utils/validation_helper.dart';

class ScheduleErrors {
  final String? startDate;
  final String? startTime;
  final String? endDate;
  final String? endTime;

  const ScheduleErrors({
    this.startDate,
    this.startTime,
    this.endDate,
    this.endTime,
  });

  static const none = ScheduleErrors();

  factory ScheduleErrors.from(
    DateTimeError error, {
    required DateTime? start,
    required DateTime? end,
    required bool startHasTime,
    required bool endHasTime,
  }) {
    switch (error) {
      case DateTimeError.startPastDate:
        return const ScheduleErrors(
          startDate: "Start date can't be in the past",
        );

      case DateTimeError.startPastTime:
        return const ScheduleErrors(
          startTime: "Start time can't be in the past",
        );

      case DateTimeError.pastDate:
        return const ScheduleErrors(
          endDate: "End date can't be in the past",
        );

      case DateTimeError.pastTime:
        return const ScheduleErrors(
          endTime: "End time can't be in the past",
        );

      case DateTimeError.invalidRange:
        final sameDay =
            start != null && end != null && _isSameDay(start, end);

        if (sameDay && startHasTime && endHasTime) {
          return const ScheduleErrors(
            endTime: 'End time must be after Start time',
          );
        }

        return const ScheduleErrors(
          endDate: "End date can't be before Start date",
        );

      case DateTimeError.none:
        return none;
    }
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}