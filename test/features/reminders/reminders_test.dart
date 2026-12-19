import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/customers/data/repositories/customers_repository_impl.dart';
import 'package:oktop_app/features/reminders/data/reminders_repository_impl.dart';
import 'package:oktop_app/features/reminders/domain/entities/reminder.dart';
import 'package:oktop_app/features/reminders/domain/logic/reminder_days.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:oktop_app/features/reminders/presentation/cubit/reminders_cubit.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class _Scheduler extends ReminderScheduler {
  bool allowed = true;
  final scheduled = <String, ({String title, String body, DateTime when})>{};
  final cancelled = <String>[];
  var inits = 0;
  @override
  Future<void> init() async => inits++;
  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<void> schedule(
      {required String key,
      required String title,
      required String body,
      required DateTime when}) async {
    scheduled[key] = (title: title, body: body, when: when);
  }

  @override
  Future<void> cancel(String key) async {
    scheduled.remove(key);
    cancelled.add(key);
  }
}

void main() {
  final now = DateTime(2026, 10, 6, 14, 30);

  group('the days', () {
    test('past, today and soon are told apart by the date only', () {
      expect(whenIs(DateTime(2026, 10, 5), now), ReminderWhen.old);
      expect(whenIs(DateTime(2026, 10, 6, 23), now), ReminderWhen.today);
      expect(whenIs(DateTime(2026, 10, 7), now), ReminderWhen.soon);
    });

    test(
        'next week is seven days on; next month keeps the day, or the last day of a short month',
        () {
      expect(nextWeek(now), DateTime(2026, 10, 13));
      expect(nextMonth(now), DateTime(2026, 11, 6));
      expect(nextMonth(DateTime(2026, 1, 31)), DateTime(2026, 2, 28));
      expect(nextMonth(DateTime(2026, 12, 15)), DateTime(2027, 1, 15));
    });

    test('a day is written and read as YYYY-MM-DD', () {
      expect(isoDay(DateTime(2026, 3, 4)), '2026-03-04');
      expect(parseDay('2026-03-04'), DateTime(2026, 3, 4));
    });
  });

  group('the reminders', () {
    late AppDatabase db;
    late _Scheduler scheduler;
    late RemindersRepositoryImpl repo;

    setUp(() async {
      db = AppDatabase.inMemory();
      scheduler = _Scheduler();
      final state = SyncStateStore(db);
      await state
          .writeJson(SyncStateStore.tenantKey, {'id': 't', 'currency': 'ILS'});
      await state.writeJson(SyncStateStore.currenciesKey, [
        {'code': 'ILS', 'exponent': 2, 'enabled': true},
      ]);
      repo = RemindersRepositoryImpl(
        db: db,
        state: state,
        customers: CustomersRepositoryImpl(
            db: db, state: state, outbox: OutboxStore(db)),
        scheduler: scheduler,
        clock: () => now,
      );
      await ChangesApplier(db).apply({
        'contacts': [
          for (final c in [
            ('a', 'أبو سامي', {'ILS': 11500}),
            ('b', 'سلمى', {'ILS': 0}),
          ])
            {
              'id': c.$1,
              'deleted': false,
              'syncVersion': 1,
              'name': c.$2,
              'phone': null,
              'notes': null,
              'balances': c.$3,
              'lastEntryAt': null,
            },
        ],
      });
    });
    tearDown(() => db.close());

    test(
        'a reminder is kept, scheduled at nine in the morning with the name and the debt',
        () async {
      expect(await repo.set('a', DateTime(2026, 10, 13)), isTrue);
      expect(await repo.dayOf('a'), DateTime(2026, 10, 13));
      final s = scheduler.scheduled['a']!;
      expect(s.when, DateTime(2026, 10, 13, 9));
      expect(s.body, 'أبو سامي: 115.00 ILS');
      expect((await repo.watch().first).single.name, 'أبو سامي');
    });

    test('setting it again replaces it; clearing cancels the notification',
        () async {
      await repo.set('a', DateTime(2026, 10, 13));
      await repo.set('a', DateTime(2026, 10, 20));
      expect(scheduler.scheduled, hasLength(1));
      expect(scheduler.scheduled['a']!.when, DateTime(2026, 10, 20, 9));
      await repo.clear('a');
      expect(await repo.dayOf('a'), isNull);
      expect(scheduler.cancelled, ['a']);
      expect(await repo.watch().first, isEmpty);
    });

    test(
        'without the permission the reminder is still kept in the list, and the answer says so',
        () async {
      scheduler.allowed = false;
      expect(await repo.set('a', DateTime(2026, 10, 13)), isFalse);
      expect(scheduler.scheduled, isEmpty);
      expect(await repo.dayOf('a'), DateTime(2026, 10, 13));
    });

    test(
        'a day that has passed is kept (it shows under old) but nothing is scheduled',
        () async {
      await repo.set('a', DateTime(2026, 10, 1));
      expect(scheduler.scheduled, isEmpty);
      expect(
          whenIs((await repo.watch().first).single.day, now), ReminderWhen.old);
    });

    test(
        'set for today after nine: it comes in a minute, and a relaunch does not repeat it',
        () async {
      await repo.set('a', DateTime(2026, 10, 6));
      expect(
          scheduler.scheduled['a']!.when, now.add(const Duration(minutes: 1)));
      scheduler.scheduled.clear();
      await repo.rescheduleAll();
      expect(scheduler.scheduled, isEmpty);
    });

    test('when the app opens again the future reminders are scheduled again',
        () async {
      await repo.set('a', DateTime(2026, 10, 13));
      scheduler.scheduled.clear(); // what a restart does
      await repo.rescheduleAll();
      expect(scheduler.scheduled.keys, ['a']);
    });

    test('another time of day moves the waiting reminders to it', () async {
      await repo.set('a', DateTime(2026, 10, 13));
      await repo.setMinuteOfDay(18 * 60 + 30);
      expect(scheduler.scheduled['a']!.when, DateTime(2026, 10, 13, 18, 30));
    });

    test('the cubit groups them: soon, today and old', () async {
      await repo.set('a', DateTime(2026, 10, 13));
      await repo.set('b', DateTime(2026, 10, 6));
      final cubit = RemindersCubit(repository: repo, clock: () => now);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(cubit.state.of(ReminderWhen.soon, now).map((r) => r.contactId),
          ['a']);
      expect(cubit.state.of(ReminderWhen.today, now).map((r) => r.contactId),
          ['b']);
      expect(cubit.state.of(ReminderWhen.old, now), isEmpty);
      await cubit.close();
    });
  });
}
