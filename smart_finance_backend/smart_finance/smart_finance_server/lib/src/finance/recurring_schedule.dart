DateTime scheduledLocalDate(int year, int month, int scheduleDay) {
  if (scheduleDay < 1 || scheduleDay > 31) {
    throw ArgumentError.value(scheduleDay, 'scheduleDay');
  }
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, scheduleDay > lastDay ? lastDay : scheduleDay);
}
