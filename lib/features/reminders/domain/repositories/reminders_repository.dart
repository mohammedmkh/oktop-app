import 'package:oktop_app/features/reminders/domain/entities/reminder.dart';

abstract class RemindersRepository {
  /// The reminders, soonest first, with what each customer owes now. Kept current.
  Stream<List<Reminder>> watch();

  /// The day set for a customer, `null` = none.
  Future<DateTime?> dayOf(String contactId);

  /// Remind about [contactId] on [day] (at 9 in the morning). Replaces an earlier reminder of the same customer.
  /// Returns `false` when the phone does not allow notifications (the reminder is still kept in the list).
  Future<bool> set(String contactId, DateTime day);

  Future<void> clear(String contactId);

  /// Schedules every future reminder again (the app opened, or the phone restarted).
  Future<void> rescheduleAll();
}
