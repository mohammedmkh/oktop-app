import 'package:oktop_app/features/reminders/domain/entities/reminder.dart';

/// `YYYY-MM-DD` of a day.
String isoDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseDay(String iso) {
  final d = DateTime.parse(iso);
  return DateTime(d.year, d.month, d.day);
}

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Past (`old`), today, or still to come (`soon`).
ReminderWhen whenIs(DateTime day, DateTime now) {
  final today = dayOf(now);
  final d = dayOf(day);
  if (d.isBefore(today)) return ReminderWhen.old;
  if (d == today) return ReminderWhen.today;
  return ReminderWhen.soon;
}

/// The quick choices: a week from today, and the same day of next month (the last day when that month is shorter).
DateTime nextWeek(DateTime now) => dayOf(now).add(const Duration(days: 7));

DateTime nextMonth(DateTime now) {
  final today = dayOf(now);
  final year = today.month == 12 ? today.year + 1 : today.year;
  final month = today.month == 12 ? 1 : today.month + 1;
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, today.day > lastDay ? lastDay : today.day);
}

/// The time of day a reminder is shown until the vendor picks another, in minutes after midnight (9:00).
const defaultReminderMinute = 9 * 60;
