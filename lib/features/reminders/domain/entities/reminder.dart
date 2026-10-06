import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';

/// A reminder to collect a customer debt on a day. Local to the phone: nothing about it is sent to the server.
class Reminder {
  const Reminder({
    required this.contactId,
    required this.name,
    required this.phone,
    required this.day,
    required this.owed,
  });

  final String contactId;
  final String name;
  final String phone;

  /// The day to remind on (the date only).
  final DateTime day;

  /// What the customer owes now, per currency (empty = nothing owed any more).
  final List<CurrencyAmount> owed;
}

/// Where a reminder stands against today.
enum ReminderWhen { old, today, soon }
