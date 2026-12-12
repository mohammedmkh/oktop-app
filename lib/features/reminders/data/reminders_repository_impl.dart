import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/customers/domain/repositories/customers_repository.dart';
import 'package:oktop_app/features/reminders/domain/entities/reminder.dart';
import 'package:oktop_app/features/reminders/domain/logic/reminder_days.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminders_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

/// The days to remind on, kept in the phone own small store (`sync_state`) as `{customerId: 'YYYY-MM-DD'}`. They are
/// never sent to the server; signing out wipes them with the rest of the phone data.
class RemindersRepositoryImpl extends RemindersRepository {
  RemindersRepositoryImpl({
    required this.db,
    required this.state,
    required this.customers,
    required this.scheduler,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase db;
  final SyncStateStore state;
  final CustomersRepository customers;
  final ReminderScheduler scheduler;
  final DateTime Function() _clock;

  static const key = 'reminders';
  static const timeKey = 'reminder_minute';

  @override
  Future<int> minuteOfDay() async {
    final raw = await state.readJson(timeKey);
    return raw is int ? raw : defaultReminderMinute;
  }

  @override
  Future<void> setMinuteOfDay(int minute) async {
    await state.writeJson(timeKey, minute);
    await rescheduleAll();
  }

  Future<Map<String, String>> _read() async {
    final raw = await state.readJson(key);
    return raw is Map
        ? {for (final e in raw.entries) '${e.key}': '${e.value}'}
        : <String, String>{};
  }

  Future<void> _write(Map<String, String> days) => state.writeJson(key, days);

  @override
  Stream<List<Reminder>> watch() => db
      .customSelect('select 1', readsFrom: {db.syncState, db.contacts})
      .watch()
      .asyncMap((_) async {
        final days = await _read();
        if (days.isEmpty) return const <Reminder>[];
        final all = await customers.watchCustomers().first;
        final byId = {for (final c in all) c.id: c};
        return [
          for (final e in days.entries)
            if (byId[e.key] != null)
              Reminder(
                contactId: e.key,
                name: byId[e.key]!.name,
                phone: byId[e.key]!.phone,
                day: parseDay(e.value),
                owed: byId[e.key]!.owed,
              ),
        ]..sort((a, b) => a.day.compareTo(b.day));
      });

  @override
  Future<DateTime?> dayOf(String contactId) async {
    final iso = (await _read())[contactId];
    return iso == null ? null : parseDay(iso);
  }

  String _body(Reminder r) {
    if (r.owed.isEmpty) return r.name;
    final amounts = r.owed
        .map((b) =>
            '${Money.format(b.amount, exponent: b.exponent)} ${b.currency}')
        .join(' + ');
    return '${r.name}: $amounts';
  }

  Future<bool> _schedule(String contactId, DateTime day,
      {bool ask = false}) async {
    final customer = await customers.watchCustomer(contactId).first;
    if (customer == null) return false;
    final now = _clock();
    var when = DateTime(
        day.year, day.month, day.day, 0, await minuteOfDay());
    if (!when.isAfter(now)) {
      // set for today after its hour: remind in a minute; a past day (or a relaunch) has nothing to wait for
      if (!ask || isoDay(day) != isoDay(now)) return true;
      when = now.add(const Duration(minutes: 1));
    }
    if (ask && !await scheduler.requestPermission()) return false;
    final r = Reminder(
        contactId: contactId,
        name: customer.name,
        phone: customer.phone,
        day: day,
        owed: customer.owed);
    await scheduler.schedule(
        key: contactId, title: 'تحصيل دين', body: _body(r), when: when);
    return true;
  }

  @override
  Future<bool> set(String contactId, DateTime day) async {
    final days = await _read();
    days[contactId] = isoDay(day);
    await _write(days);
    return _schedule(contactId, day, ask: true);
  }

  @override
  Future<void> clear(String contactId) async {
    final days = await _read();
    if (days.remove(contactId) != null) await _write(days);
    await scheduler.cancel(contactId);
  }

  @override
  Future<void> rescheduleAll() async {
    for (final e in (await _read()).entries) {
      await _schedule(e.key, parseDay(e.value));
    }
  }
}
