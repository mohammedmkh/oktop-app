import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/currencies/data/repositories/currencies_repository_impl.dart';
import 'package:oktop_app/features/home/data/repositories/cash_repository_impl.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class _NoApi implements ApiConsumer {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Online implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;
}

void main() {
  late AppDatabase db;
  late SyncStateStore state;
  late CashRepositoryImpl repo;

  setUp(() async {
    db = AppDatabase.inMemory();
    state = SyncStateStore(db);
    repo = CashRepositoryImpl(
      db: db,
      state: state,
      currencies: CurrenciesRepositoryImpl(
          db: db, state: state, api: _NoApi(), networkInfo: _Online()),
    );
    await state
        .writeJson(SyncStateStore.tenantKey, {'id': 't', 'currency': 'ILS'});
    await state.writeJson(SyncStateStore.currenciesKey, [
      {'code': 'ILS', 'symbol': 'S', 'exponent': 2, 'enabled': true},
      {'code': 'USD', 'symbol': 'D', 'exponent': 2, 'enabled': true},
    ]);
    await state.writeJson(SyncStateStore.settingsKey, {
      'currencies': ['USD']
    });
  });
  tearDown(() => db.close());

  Future<void> pending(Map<String, dynamic> payload,
          {String status = 'pending'}) =>
      db.into(db.outbox).insert(OutboxCompanion.insert(
          kind: 'transaction',
          payload: payload,
          createdAtMs: 1,
          state: Value(status)));

  test('a new business starts at zero in each currency, the default first',
      () async {
    final cash = await repo.watchCash().first;
    expect(cash.map((c) => c.currency), ['ILS', 'USD']);
    expect(cash.every((c) => c.balance == 0), isTrue);
  });

  test('the server figures: opening + income + repayments - expenses',
      () async {
    await state.writeJson(SyncStateStore.cashKey, [
      {
        'currency': 'ILS',
        'exponent': 2,
        'opening': 10000,
        'income': 3500,
        'repayments': 2000,
        'expenses': 1200,
        'balance': 14300
      },
    ]);
    final ils = (await repo.watchCash().first).first;
    expect(ils.balance, 14300);
    expect(ils.income, 5500); // income and repayments received
    expect(ils.expense, 1200);
  });

  test(
      'what the phone recorded and has not sent yet is added; a debt is not cash',
      () async {
    await state.writeJson(SyncStateStore.cashKey, [
      {
        'currency': 'ILS',
        'exponent': 2,
        'opening': 0,
        'income': 1000,
        'repayments': 0,
        'expenses': 0,
        'balance': 1000
      },
    ]);
    await pending({'amount': 500, 'currency': 'ILS', 'status': 'confirmed'});
    await pending({'amount': 200, 'currency': 'ILS', 'entryKind': 'expense'});
    await pending({'amount': 300, 'currency': 'ILS', 'entryKind': 'repayment'});
    await pending({'amount': 9999, 'currency': 'ILS', 'entryKind': 'debt'});
    await pending({'amount': 700, 'currency': 'ILS', 'status': 'debt'});
    await pending({'amount': 111, 'currency': 'USD', 'status': 'confirmed'});
    // a refused item is not cash
    await pending({'amount': 5000, 'currency': 'ILS', 'status': 'confirmed'},
        status: 'rejected');
    final cash = {for (final c in await repo.watchCash().first) c.currency: c};
    expect(cash['ILS']!.balance, 1000 + 500 - 200 + 300);
    expect(cash['USD']!.balance, 111);
  });

  test('a currency the business no longer lists still shows while it has cash',
      () async {
    await state.writeJson(SyncStateStore.cashKey, [
      {
        'currency': 'JOD',
        'exponent': 3,
        'opening': 0,
        'income': 2000,
        'repayments': 0,
        'expenses': 0,
        'balance': 2000
      },
    ]);
    final cash = await repo.watchCash().first;
    expect(cash.map((c) => c.currency), ['ILS', 'USD', 'JOD']);
    expect(cash.last.exponent, 3);
  });
}
