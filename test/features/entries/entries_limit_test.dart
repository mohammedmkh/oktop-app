import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/limit_info.dart';
import 'package:oktop_app/features/currencies/data/repositories/currencies_repository_impl.dart';
import 'package:oktop_app/features/entries/data/repositories/entries_repository_impl.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/entries_limit.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class _Api implements ApiConsumer {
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
  late EntriesLimit limit;
  late EntriesRepositoryImpl repo;
  var n = 0;

  setUp(() async {
    db = AppDatabase.inMemory();
    state = SyncStateStore(db);
    limit = EntriesLimit(db, state);
    repo = EntriesRepositoryImpl(
      db: db,
      outbox: OutboxStore(db,
          nowMs: () => 1,
          readOnly: () async {
            final e = await state.readJson(SyncStateStore.entitlementsKey);
            return e is Map && e['readOnly'] == true;
          }),
      state: state,
      limit: limit,
      currenciesRepository: CurrenciesRepositoryImpl(
          db: db, state: state, api: _Api(), networkInfo: _Online()),
      api: _Api(),
      networkInfo: _Online(),
      newId: () => 'id${++n}',
    );
    n = 0;
    await state
        .writeJson(SyncStateStore.tenantKey, {'id': 't', 'currency': 'ILS'});
    await state.writeJson(SyncStateStore.currenciesKey, [
      {'code': 'ILS', 'symbol': 'S', 'exponent': 2, 'enabled': true},
    ]);
    await ChangesApplier(db).apply({
      'ledgers': [
        {
          'id': 'l1',
          'deleted': false,
          'syncVersion': 1,
          'type': 'payments',
          'showTime': false,
          'configured': true
        },
      ],
    });
  });
  tearDown(() => db.close());

  Future<void> plan(
      {int? entriesLimit, int used = 0, String whatsapp = ''}) async {
    await state.writeJson(SyncStateStore.entitlementsKey, {
      'features': {},
      'limits': {'entries_total': entriesLimit},
      'usage': {'entries_total': used},
    });
    await state.writeJson(SyncStateStore.supportKey, {'whatsapp': whatsapp});
  }

  NewEntry entry() => const NewEntry(
      businessDate: '2026-10-03', amount: 1000, currency: 'ILS', note: 'x');

  test(
      'subscription read only: nothing new is recorded; renewed: recorded again',
      () async {
    await state.writeJson(SyncStateStore.entitlementsKey,
        {'features': {}, 'limits': {}, 'usage': {}, 'readOnly': true});
    final refused = await repo.addEntry(entry());
    expect(refused.fold((f) => f.code, (_) => null), 'SUBSCRIPTION_INACTIVE');
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(await db.select(db.outbox).get(), isEmpty);
    // the next pull after renewal says false
    await state.writeJson(SyncStateStore.entitlementsKey,
        {'features': {}, 'limits': {}, 'usage': {}, 'readOnly': false});
    expect((await repo.addEntry(entry())).isRight(), isTrue);
  });

  test('no limit (a paid plan): entries are recorded', () async {
    await plan(entriesLimit: null, used: 999999);
    expect((await repo.addEntry(entry())).isRight(), isTrue);
  });

  test('room left: recorded; at the limit: told at once, nothing is recorded',
      () async {
    await plan(entriesLimit: 3, used: 1, whatsapp: '970599123456');
    expect((await repo.addEntry(entry())).isRight(), isTrue); // 2 of 3
    expect((await repo.addEntry(entry())).isRight(),
        isTrue); // 3 of 3 (the one waiting counts)
    final refused = await repo.addEntry(entry());
    final info = refused.fold(LimitInfo.of, (_) => null);
    expect(info, isNotNull);
    expect(info!.limit, 3);
    expect(info.whatsapp, '970599123456');
    expect(await db.select(db.transactions).get(), hasLength(2));
    expect(await db.select(db.outbox).get(), hasLength(2));
  });

  test('what is waiting to be sent counts; a refused (rejected) item does not',
      () async {
    await plan(entriesLimit: 2, used: 0);
    await db.into(db.outbox).insert(OutboxCompanion.insert(
        kind: 'transaction',
        payload: {'status': 'confirmed'},
        createdAtMs: 1,
        state: const Value('rejected')));
    expect((await limit.reached(adding: 2)), isNull);
    expect((await limit.reached(adding: 3)), isNotNull);
  });

  test('a page of several lines must fit as a whole', () async {
    await plan(entriesLimit: 10, used: 8);
    expect(await limit.reached(adding: 2), isNull);
    final over = await limit.reached(adding: 3);
    expect(over?.code, 'ENTRIES_LIMIT');
    expect(over?.extensions['limit'], 10);
  });

  test('before the first sync there is no information and nothing is blocked',
      () async {
    expect(await limit.reached(), isNull);
  });
}
