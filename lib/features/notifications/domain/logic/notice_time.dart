bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// The hour for today's notices, the month and day for older ones.
String noticeTime(DateTime at, DateTime now) {
  String two(int v) => v.toString().padLeft(2, '0');
  return isSameDay(at, now)
      ? '${two(at.hour)}:${two(at.minute)}'
      : '${two(at.month)}-${two(at.day)}';
}
