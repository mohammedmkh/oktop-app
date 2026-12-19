import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/customers/data/repositories/customers_repository_impl.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

void main() {
  late AppDatabase db;
  late CustomersRepositoryImpl repo;

  setUp(() async {
    db = AppDatabase.inMemory();
    final state = SyncStateStore(db);
    repo =
        CustomersRepositoryImpl(db: db, state: state, outbox: OutboxStore(db));
    await state
        .writeJson(SyncStateStore.tenantKey, {'id': 't', 'currency': 'ILS'});
    await state.writeJson(SyncStateStore.currenciesKey, [
      {'code': 'ILS', 'exponent': 2, 'enabled': true},
      {'code': 'USD', 'exponent': 2, 'enabled': true},
      {'code': 'JOD', 'exponent': 3, 'enabled': true},
    ]);
    await ChangesApplier(db).apply({
      'contacts': [
        {
          'id': 'a',
          'deleted': false,
          'syncVersion': 1,
          'name': 'Abu Sami',
          'phone': null,
          'notes': null,
          'balances': {'USD': 2000, 'ILS': 11500},
          'lastEntryAt': null,
        },
      ],
    });
  });
  tearDown(() => db.close());

  Future<void> pending(Map<String, dynamic> payload) =>
      db.into(db.outbox).insert(OutboxCompanion.insert(
          kind: 'transaction', payload: payload, createdAtMs: 1));

  test(
      'cancelling a debt the server already counted lowers the balance at once, and bringing it back raises it',
      () async {
    await ChangesApplier(db).apply({
      'transactions': [
        {
          'id': 'e1',
          'deleted': false,
          'syncVersion': 2,
          'businessDate': '2026-10-01',
          'occurredAt': null,
          'recordedAt': '2026-10-01T10:00:00.000Z',
          'contactId': 'a',
          'counterpartyName': 'Abu Sami',
          'counterpartyPhone': null,
          'amount': 3000,
          'currency': 'ILS',
          'channelId': null,
          'status': 'confirmed',
          'note': null,
          'fields': <String, dynamic>{},
          'entryKind': 'debt',
          'source': 'manual',
          'captureId': null,
          'captureRowIndex': null,
          'duplicateState': 'none',
          'duplicateOf': null,
          'version': 1,
        },
      ],
    });
    Future<void> status(String s) async {
      await db.into(db.outbox).insert(OutboxCompanion.insert(
          kind: 'transaction.status',
          payload: {'transactionId': 'e1', 'status': s},
          createdAtMs: 1));
      await (db.update(db.transactions)..where((t) => t.id.equals('e1')))
          .write(TransactionsCompanion(status: Value(s)));
    }

    await status('void');
    expect((await repo.watchCustomer('a').first)!.balances.first.amount,
        11500 - 3000);
    await status('confirmed');
    expect((await repo.watchCustomer('a').first)!.balances.first.amount, 11500);
  });

  test(
      'bringing back a debt the server had already cancelled raises the balance at once',
      () async {
    // the cancel was sent and the pull brought the lower balance (115 - 30); only the undo is waiting
    await db.customStatement(
        "update contacts set balances = '{\"ILS\":8500,\"USD\":2000}' where id = 'a'");
    await ChangesApplier(db).apply({
      'transactions': [
        {
          'id': 'e2',
          'deleted': false,
          'syncVersion': 3,
          'businessDate': '2026-10-01',
          'occurredAt': null,
          'recordedAt': '2026-10-01T10:00:00.000Z',
          'contactId': 'a',
          'counterpartyName': 'Abu Sami',
          'counterpartyPhone': null,
          'amount': 3000,
          'currency': 'ILS',
          'channelId': null,
          'status': 'confirmed',
          'note': null,
          'fields': <String, dynamic>{},
          'entryKind': 'debt',
          'source': 'manual',
          'captureId': null,
          'captureRowIndex': null,
          'duplicateState': 'none',
          'duplicateOf': null,
          'version': 1,
        },
      ],
    });
    await db.into(db.outbox).insert(OutboxCompanion.insert(
        kind: 'transaction.status',
        payload: {'transactionId': 'e2', 'status': 'confirmed'},
        createdAtMs: 1));
    expect((await repo.watchCustomer('a').first)!.balances.first.amount, 11500);
  });

  test('a debt just recorded and not sent yet is not late', () async {
    await pending({
      'contactId': 'a',
      'entryKind': 'debt',
      'currency': 'ILS',
      'amount': 1000
    });
    final a = (await repo.watchCustomer('a').first)!;
    expect(CustomersListState.isLate(a, DateTime.now()), isFalse);
  });

  test('one balance per currency, the default currency first, never mixed',
      () async {
    final a = (await repo.watchCustomer('a').first)!;
    expect(a.balances.map((b) => b.currency), ['ILS', 'USD']);
    expect(a.balances.map((b) => b.amount), [11500, 2000]);
    expect(a.owed, hasLength(2));
    expect(a.standing, CustomerStanding.owes);
  });

  test(
      'what the phone recorded and has not sent yet changes the balance at once',
      () async {
    await pending({
      'contactId': 'a',
      'entryKind': 'repayment',
      'currency': 'USD',
      'amount': 2000
    });
    await pending({
      'contactId': 'a',
      'entryKind': 'debt',
      'currency': 'JOD',
      'amount': 5000
    });
    await pending({
      'contactId': 'a',
      'entryKind': 'payment', // not a debt: ignored
      'currency': 'ILS',
      'amount': 999
    });
    final a = (await repo.watchCustomer('a').first)!;
    // the dollars are settled and disappear; the dinars appear with their 3 decimals
    expect(a.balances.map((b) => b.currency), ['ILS', 'JOD']);
    expect(a.balances.last.amount, 5000);
    expect(a.balances.last.exponent, 3);
  });

  test('a customer who paid everything in every currency is settled', () async {
    await pending({
      'contactId': 'a',
      'entryKind': 'repayment',
      'currency': 'ILS',
      'amount': 11500
    });
    await pending({
      'contactId': 'a',
      'entryKind': 'repayment',
      'currency': 'USD',
      'amount': 2000
    });
    final a = (await repo.watchCustomer('a').first)!;
    expect(a.balances, isEmpty);
    expect(a.standing, CustomerStanding.settled);
    expect(await repo.watchCustomers(onlyOwing: true).first, isEmpty);
  });

  test(
      'this month\'s debts count against the monthly limit: a warning level that stays full above it',
      () async {
    final now = DateTime.now();
    String day(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    Map<String, dynamic> debt(String id, int amount,
            {String date = '',
            String status = 'confirmed',
            String currency = 'ILS'}) =>
        {
          'id': id,
          'deleted': false,
          'syncVersion': 2,
          'businessDate': date.isEmpty ? day(now) : date,
          'occurredAt': null,
          'recordedAt': '2026-10-01T10:00:00.000Z',
          'contactId': 'a',
          'counterpartyName': 'Abu Sami',
          'counterpartyPhone': null,
          'amount': amount,
          'currency': currency,
          'channelId': null,
          'status': status,
          'note': null,
          'fields': <String, dynamic>{},
          'entryKind': 'debt',
          'source': 'manual',
          'captureId': null,
          'captureRowIndex': null,
          'duplicateState': 'none',
          'duplicateOf': null,
          'version': 1,
        };
    await SyncStateStore(db)
        .writeJson(SyncStateStore.settingsKey, {'monthlyDebtLimit': 30000});
    await ChangesApplier(db).apply({
      'transactions': [
        debt('d1', 20000),
        debt('d2', 14000),
        debt('old', 90000,
            date: day(DateTime(now.year, now.month, 1)
                .subtract(const Duration(days: 1)))),
        debt('gone', 50000, status: 'void'),
        debt('usd', 70000, currency: 'USD'),
      ],
    });
    final a = (await repo.watchCustomer('a').first)!;
    expect(a.monthTaken,
        34000); // not last month's, not the cancelled one, not dollars
    expect(a.limitLevel, DebtLimitLevel.reached);
    expect(a.limitUsed, 1.0);
    expect(a.limitPercent, 113);
  });

  test(
      'deleting a person and undoing it puts back the same person, and tells the server both ways',
      () async {
    await repo.deleteCustomer('a');
    expect(await repo.watchCustomer('a').first, isNull);
    await repo.restoreCustomer('a');
    final a = (await repo.watchCustomer('a').first)!;
    expect(a.balances.map((b) => '${b.currency}:${b.amount}'),
        ['ILS:11500', 'USD:2000']);
    final facts = await db.select(db.outbox).get();
    expect(facts.map((f) => f.payload['archived']), [true, false]);
  });
}
