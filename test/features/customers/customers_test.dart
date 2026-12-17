import 'package:oktop_app/features/sync/data/datasources/entries_limit.dart';
import 'package:oktop_app/features/currencies/data/repositories/currencies_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/customers/data/repositories/customers_repository_impl.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:oktop_app/features/entries/data/repositories/entries_repository_impl.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

Map<String, dynamic> contact(String id, String name,
        {String? phone, Map<String, int> balances = const {}, String? last}) =>
    {
      'id': id,
      'deleted': false,
      'syncVersion': 1,
      'name': name,
      'phone': phone,
      'notes': null,
      'balances': balances,
      'lastEntryAt': last,
    };

Map<String, dynamic> tx(
        String id, String contactId, String kind, int amount, String date) =>
    {
      'id': id,
      'deleted': false,
      'syncVersion': 2,
      'businessDate': date,
      'recordedAt': '${date}T10:00:00Z',
      'contactId': contactId,
      'counterpartyName': 'x',
      'amount': amount,
      'currency': 'ILS',
      'status': 'confirmed',
      'fields': {},
      'entryKind': kind,
      'source': 'manual',
      'duplicateState': 'none',
      'version': 1,
    };

class _NoApi implements ApiConsumer {
  @override
  Future put(String path, {data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('no API in this test');
}

class _Online implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;
}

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
    ]);
    await ChangesApplier(db).apply({
      'contacts': [
        contact('a', 'أبو سامي',
            phone: '0591',
            balances: {'ILS': 30000},
            last: '2026-10-02T10:00:00Z'),
        contact('b', 'سلمى', balances: {}, last: '2026-10-03T10:00:00Z'),
        contact('c', 'منى', balances: {'ILS': -500}),
        contact('d', 'خالد',
            phone: '0599',
            balances: {'ILS': 100},
            last: '2026-09-01T10:00:00Z'),
      ],
    });
  });
  tearDown(() => db.close());

  test(
      'the balance is the one that came with the customer, never added up from entries',
      () async {
    // entries on the phone say 999, the server's balance says 300.00: the balance wins
    await ChangesApplier(db).apply({
      'transactions': [tx('t1', 'a', 'debt', 99900, '2026-10-02')],
    });
    final a =
        (await repo.watchCustomers().first).firstWhere((c) => c.id == 'a');
    expect(a.balances.single.amount, 30000);
    expect(a.balances.single.currency, 'ILS');
    expect(a.standing, CustomerStanding.owes);
    expect(a.balances.single.exponent, 2);
  });

  test('standing: owes, settled (no balance), credit (negative)', () async {
    final all = {
      for (final c in await repo.watchCustomers().first) c.id: c.standing
    };
    expect(all['a'], CustomerStanding.owes);
    expect(all['b'], CustomerStanding.settled);
    expect(all['c'], CustomerStanding.credit);
  });

  test('the one with the latest entry is first, those with none are last',
      () async {
    final order = (await repo.watchCustomers().first).map((c) => c.id).toList();
    expect(order, ['b', 'a', 'd', 'c']);
  });

  test('the "owes" filter and the search by name or phone', () async {
    expect((await repo.watchCustomers(onlyOwing: true).first).map((c) => c.id),
        ['a', 'd']);
    expect((await repo.watchCustomers(search: 'سلمى').first).single.id, 'b');
    expect((await repo.watchCustomers(search: '0599').first).single.id, 'd');
    expect(
        (await repo.watchCustomers(search: '0599', onlyOwing: true).first)
            .single
            .id,
        'd');
  });

  test('one customer, kept current', () async {
    expect((await repo.watchCustomer('a').first)!.name, 'أبو سامي');
    expect(await repo.watchCustomer('nope').first, isNull);
  });

  test('a customer\'s entries are only theirs', () async {
    await ChangesApplier(db).apply({
      'transactions': [
        tx('t1', 'a', 'debt', 100, '2026-10-01'),
        tx('t2', 'a', 'repayment', 40, '2026-10-02'),
        tx('t3', 'b', 'debt', 70, '2026-10-02'),
      ],
    });
    final entries = EntriesRepositoryImpl(
        db: db,
        outbox: OutboxStore(db),
        state: SyncStateStore(db),
        limit: EntriesLimit(db, SyncStateStore(db)),
        currenciesRepository: CurrenciesRepositoryImpl(
            db: db,
            state: SyncStateStore(db),
            api: _NoApi(),
            networkInfo: _Online()),
        api: _NoApi(),
        networkInfo: _Online());
    final list =
        await entries.watchEntries(const EntryQuery(contactId: 'a')).first;
    expect(list.map((e) => e.id), ['t2', 't1']);
    expect(list.first.entryKind, 'repayment');
  });

  test(
      'a personal notebook: customers and traders are one list, who owes him apart from whom he owes',
      () {
    CustomerItem person(String id, String kind, int amount) => CustomerItem(
            id: id,
            name: id,
            phone: '',
            kind: kind,
            lastEntryAt: null,
            balances: [
              CurrencyAmount(currency: 'ILS', exponent: 2, amount: amount)
            ]);
    final state = CustomersListState(
        personal: true,
        kind: 'all',
        people: [person('a', 'customer', 500), person('b', 'trader', 300)]);
    expect(state.owedTotal.single.amount, 500);
    expect(state.iOweTotal.single.amount, 300);
    expect(state.countOf(PeopleFilter.all), 2);
    expect(state.countOf(PeopleFilter.owing), 1);
    expect(state.countOf(PeopleFilter.weOwe), 1);
    expect(state.filters, contains(PeopleFilter.weOwe));
  });
}
