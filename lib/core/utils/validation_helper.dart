enum DateTimeError {
  none,
  pastDate,
  pastTime,
  invalidRange,
  startPastDate,
  startPastTime,
}

abstract class DateTimeValidator {
  static DateTime _floorToMinute(DateTime dateTime) {
    return DateTime(
      dateTime.year,
      dateTime.month,
      dateTime.day,
      dateTime.hour,
      dateTime.minute,
    );
  }

  static DateTime _dateOnly(DateTime dateTime) {
    return DateTime(
      dateTime.year,
      dateTime.month,
      dateTime.day,
    );
  }

  static DateTimeError check(
    DateTime? dateTime, {
    DateTime? now,
    bool hasTime = true,
  }) {
    if (dateTime == null) return DateTimeError.none;

    final current = _floorToMinute(now ?? DateTime.now());

    final today = _dateOnly(current);
    final pickedDay = _dateOnly(dateTime);

    if (pickedDay.isBefore(today)) {
      return DateTimeError.pastDate;
    }

    if (hasTime && _floorToMinute(dateTime).isBefore(current)) {
      return DateTimeError.pastTime;
    }

    return DateTimeError.none;
  }

  static DateTimeError checkStart(
    DateTime? start, {
    DateTime? now,
    bool hasTime = true,
  }) {
    if (start == null) return DateTimeError.none;

    final current = _floorToMinute(now ?? DateTime.now());

    final today = _dateOnly(current);
    final pickedDay = _dateOnly(start);

    if (pickedDay.isBefore(today)) {
      return DateTimeError.startPastDate;
    }

    if (hasTime && _floorToMinute(start).isBefore(current)) {
      return DateTimeError.startPastTime;
    }

    return DateTimeError.none;
  }

 static DateTimeError checkRange(
    DateTime? start,
    DateTime? end, {
    DateTime? now,
    bool validateStart = true,
    bool validateEnd = true,
    bool startHasTime = true,
    bool endHasTime = true,
  }) {
    if (validateStart) {
      final startError = checkStart(
        start,
        now: now,
        hasTime: startHasTime,
      );

      if (startError != DateTimeError.none) {
        return startError;
      }
    }

    if (validateEnd) {
      final endError = check(
        end,
        now: now,
        hasTime: endHasTime,
      );

      if (endError != DateTimeError.none) {
        return endError;
      }
    }

   if (start != null && end != null) {
      if (startHasTime && endHasTime) {
        if (!_floorToMinute(end).isAfter(_floorToMinute(start))) {
          return DateTimeError.invalidRange;
        }
      } else {
       if (_dateOnly(end).isBefore(_dateOnly(start))) {
          return DateTimeError.invalidRange;
        }
      }
    }

    return DateTimeError.none;
  }
}