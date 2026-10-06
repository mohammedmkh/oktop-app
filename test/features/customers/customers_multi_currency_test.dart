import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/customers/data/repositories/customers_repository_impl.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

void main() {
  late AppDatabase db;
  late CustomersRepositoryImpl repo;

  setUp(() async {
    db = AppDatabase.inMemory();
    final state = SyncStateStore(db);
    repo = CustomersRepositoryImpl(db: db, state: state, outbox: OutboxStore(db));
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

  test('one balance per currency, the default currency first, never mixed',
      () async {
    final a = (await repo.watchCustomer('a').first)!;
    expect(a.balances.map((b) => b.currency), ['ILS', 'USD']);
    expect(a.balances.map((b) => b.amount), [11500, 2000]);
    expect(a.owed, hasLength(2));
    expect(a.standing, CustomerStanding.owes);
  });

  test('what the phone recorded and has not sent yet changes the balance at once',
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
}
