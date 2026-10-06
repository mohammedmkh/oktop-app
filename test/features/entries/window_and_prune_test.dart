import 'package:oktop_app/features/sync/data/datasources/entries_limit.dart';
import 'package:oktop_app/features/currencies/data/repositories/currencies_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/error_model.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/features/entries/data/repositories/entries_repository_impl.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/logic/local_window.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entries_list_cubit.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/pruner.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class FakeNetwork implements NetworkInfo {
  bool connected = true;
  @override
  Future<bool> get isConnected async => connected;
}

class FakeApi implements ApiConsumer {
  @override
  Future put(String path, {data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
  final calls = <Map<String, dynamic>>[];
  Object? error;
  List<Map<String, dynamic>> data = [];
  int total = 0;

  @override
  Future get(String path,
      {Object? data, Map<String, dynamic>? queryParameters}) async {
    calls.add(queryParameters ?? {});
    if (error != null) throw error!;
    return {
      'data': this.data,
      'meta': {
        'page': queryParameters!['page'],
        'pageSize': 50,
        'total': total
      },
    };
  }

  @override
  Future post(String path,
          {data,
          Map<String, dynamic>? queryParameters,
          bool isFormData = false}) =>
      throw UnimplementedError();
  @override
  Future patch(String path,
          {data,
          Map<String, dynamic>? queryParameters,
          bool isFormData = false}) =>
      throw UnimplementedError();
  @override
  Future delete(String path,
          {Object? data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
}

Map<String, dynamic> serverTx(String id, String date) => {
      'id': id,
      'businessDate': date,
      'counterpartyName': 'قديم',
      'counterpartyPhone': null,
      'amount': 12345,
      'currency': 'JOD',
      'status': 'confirmed',
      'entryKind': 'payment',
      'duplicateState': 'none',
    };

Map<String, dynamic> localTx(String id, String date,
        {String status = 'confirmed',
        int v = 5,
        String? captureId,
        String dup = 'none'}) =>
    {
      'id': id,
      'deleted': false,
      'syncVersion': v,
      'businessDate': date,
      'recordedAt': '${date}T10:00:00Z',
      'amount': 100,
      'currency': 'ILS',
      'status': status,
      'fields': {},
      'entryKind': 'payment',
      'source': 'manual',
      'captureId': captureId,
      'duplicateState': dup,
      'version': 1,
    };

void main() {
  final today = DateTime(2026, 10, 3);

  group('the local window', () {
    test(
        'the first day is today minus the window; that day is on the phone, the day before is not',
        () {
      final w = LocalWindow(days: 90, today: today);
      expect(w.firstDay, '2026-07-05');
      expect(w.isWithin('2026-07-05'), isTrue);
      expect(w.isWithin('2026-07-04'), isFalse);
      expect(w.isWithin('2026-10-03'), isTrue);
      expect(w.lastOlderDay, '2026-07-04');
    });

    test('a different window moves the line', () {
      final w = LocalWindow(days: 30, today: today);
      expect(w.firstDay, '2026-09-03');
      expect(w.isWithin('2026-09-02'), isFalse);
    });
  });

  group('reading old entries online', () {
    late AppDatabase db;
    late FakeApi api;
    late FakeNetwork network;
    late EntriesRepositoryImpl repo;

    setUp(() async {
      db = AppDatabase.inMemory();
      api = FakeApi();
      network = FakeNetwork();
      final state = SyncStateStore(db);
      await state.writeJson(SyncStateStore.currenciesKey, [
        {'code': 'JOD', 'exponent': 3, 'enabled': true},
      ]);
      repo = EntriesRepositoryImpl(
          db: db,
          outbox: OutboxStore(db),
          state: state,
          limit: EntriesLimit(db, state),
          currenciesRepository: CurrenciesRepositoryImpl(
              db: db, state: state, api: api, networkInfo: network),
          api: api,
          networkInfo: network);
    });
    tearDown(() => db.close());

    test(
        'the request carries the range, the customer and the search; voided ones are left out',
        () async {
      api.data = [serverTx('o1', '2026-05-01')];
      api.total = 1;
      final r = await repo.fetchOnline(
          const EntryQuery(
              search: 'قديم',
              from: '2026-05-01',
              to: '2026-05-31',
              contactId: 'c1'),
          page: 2);
      final q = api.calls.single;
      expect(q['page'], 2);
      expect(q['sort'], '-businessDate');
      expect(q['q'], 'قديم');
      expect(q['filter[businessDate][gte]'], '2026-05-01');
      expect(q['filter[businessDate][lte]'], '2026-05-31');
      expect(q['filter[contactId]'], 'c1');
      expect(q['filter[status][in]'], 'unverified,confirmed,debt');
      final page = r.getOrElse(() => throw StateError('failed'));
      expect(page.items.single.amount, 12345);
      expect(page.items.single.exponent, 3);
      expect(page.total, 1);
    });

    test('what comes from the server is shown, not stored', () async {
      api.data = [serverTx('o1', '2026-05-01')];
      await repo.fetchOnline(const EntryQuery(from: '2026-05-01'));
      expect(await db.select(db.transactions).get(), isEmpty);
    });

    test('offline: a clear code, no request, nothing partial', () async {
      network.connected = false;
      final r = await repo.fetchOnline(const EntryQuery(from: '2026-05-01'));
      expect(r.fold((f) => f.code, (_) => ''), 'NETWORK_ERROR');
      expect(api.calls, isEmpty);
    });

    test('a server error comes back as its code', () async {
      api.error =
          ServerException(const ErrorModel(code: 'RATE_LIMITED', status: 429));
      final r = await repo.fetchOnline(const EntryQuery(from: '2026-05-01'));
      expect(r.fold((f) => f.code, (_) => ''), 'RATE_LIMITED');
    });

    group('the list decides: phone or server', () {
      late EntriesListCubit cubit;
      setUp(() {
        cubit = EntriesListCubit(
          watchEntriesUseCase: WatchEntriesUseCase(repository: repo),
          getLocalWindowDaysUseCase:
              GetLocalWindowDaysUseCase(repository: repo),
          fetchOnlineEntriesUseCase:
              FetchOnlineEntriesUseCase(repository: repo),
          clock: () => today,
        );
      });
      tearDown(() => cubit.close());

      Future<void> settle() =>
          Future<void>.delayed(const Duration(milliseconds: 50));

      test('a range inside the window never touches the server', () async {
        await settle();
        cubit.setRange('2026-09-01', '2026-10-03');
        await settle();
        expect(cubit.state.online, isFalse);
        expect(api.calls, isEmpty);
      });

      test('a range that starts before the window is read online and not kept',
          () async {
        await settle();
        api.data = [serverTx('o1', '2026-05-01'), serverTx('o2', '2026-05-02')];
        api.total = 2;
        cubit.setRange('2026-05-01', '2026-05-31');
        await settle();
        expect(cubit.state.online, isTrue);
        expect(cubit.state.entries!.map((e) => e.id), ['o1', 'o2']);
        expect(cubit.state.failureCode, isNull);
        expect(await db.select(db.transactions).get(), isEmpty);
      });

      test(
          'offline and out of the window: it says so, with an empty list, never a partial one',
          () async {
        await settle();
        network.connected = false;
        cubit.setRange('2026-05-01', '2026-05-31');
        await settle();
        expect(cubit.state.online, isTrue);
        expect(cubit.state.failureCode, 'NETWORK_ERROR');
        expect(cubit.state.entries, isEmpty);

        network.connected = true;
        api.data = [serverTx('o1', '2026-05-01')];
        api.total = 1;
        cubit.retryOnline();
        await settle();
        expect(cubit.state.failureCode, isNull);
        expect(cubit.state.entries, hasLength(1));
      });

      test(
          'the next online page is added, and clearing the range goes back to the phone',
          () async {
        await settle();
        api.data = [serverTx('o1', '2026-05-01')];
        api.total = 2;
        cubit.setRange('2026-05-01', '2026-05-31');
        await settle();
        expect(cubit.state.mayHaveMore, isTrue);
        api.data = [serverTx('o2', '2026-05-02')];
        cubit.loadMore();
        await settle();
        expect(cubit.state.entries!.map((e) => e.id), ['o1', 'o2']);
        expect(api.calls.last['page'], 2);

        cubit.setRange(null, null);
        await settle();
        expect(cubit.state.online, isFalse);
      });
    });
  });

  group('pruning', () {
    late AppDatabase db;
    late SyncStateStore state;
    late Pruner pruner;
    var clock = DateTime(2026, 10, 3, 12);

    setUp(() async {
      db = AppDatabase.inMemory();
      state = SyncStateStore(db);
      clock = DateTime(2026, 10, 3, 12);
      pruner = Pruner(db, state, clock: () => clock);
      await state.write(SyncStateStore.localWindowDaysKey,
          '90'); // the first day on the phone is 2026-07-05
    });
    tearDown(() => db.close());

    Future<List<String>> left() async =>
        [for (final t in await db.select(db.transactions).get()) t.id]..sort();

    test('removes old, settled, synced entries and keeps everything else',
        () async {
      await ChangesApplier(db).apply({
        'transactions': [
          localTx('old-confirmed', '2026-06-01'),
          localTx('old-void', '2026-06-01', status: 'void'),
          localTx('old-debt', '2026-06-01', status: 'debt'), // unsettled
          localTx('old-unverified', '2026-06-01',
              status: 'unverified'), // unsettled
          localTx('old-suspected', '2026-06-01',
              dup: 'suspected'), // waiting for an answer
          localTx('old-unsynced', '2026-06-01',
              v: 0), // the server may not have it
          localTx('edge', '2026-07-05'), // the first day of the window stays
          localTx('recent', '2026-10-01'),
        ],
      });
      final removed = await pruner.prune();
      expect(removed, 2);
      expect(await left(), [
        'edge',
        'old-debt',
        'old-suspected',
        'old-unsynced',
        'old-unverified',
        'recent'
      ]);
    });

    test('never removes what is in the send queue, whatever its state',
        () async {
      await ChangesApplier(db).apply({
        'transactions': [
          localTx('queued-tx', '2026-06-01'),
          localTx('edited', '2026-06-01'),
          localTx('committed', '2026-06-01'),
          localTx('refused', '2026-06-01'),
          localTx('free', '2026-06-01'),
        ],
      });
      final outbox = OutboxStore(db);
      await outbox.record(
          kind: 'transaction',
          payload: {'id': 'queued-tx'},
          applyLocal: () async {});
      await outbox.record(
          kind: 'transaction.edit',
          payload: {'eventId': 'e1', 'transactionId': 'edited', 'changes': {}},
          applyLocal: () async {});
      await outbox.record(
        kind: 'capture.commit',
        payload: {
          'captureId': 'p',
          'rows': [
            {'rowIndex': 0, 'transactionId': 'committed', 'final': {}}
          ]
        },
        applyLocal: () async {},
      );
      await outbox.record(
          kind: 'transaction.status',
          payload: {
            'eventId': 'e2',
            'transactionId': 'refused',
            'status': 'void'
          },
          applyLocal: () async {});
      await outbox.markRejected((await outbox.pending()).last.id,
          reason: 'invalid_status');

      await pruner.prune();
      expect(await left(), ['committed', 'edited', 'queued-tx', 'refused']);
    });

    test('keeps the entries of a page that is still being read or reviewed',
        () async {
      await ChangesApplier(db).apply({
        'captures': [
          {
            'id': 'p-ready',
            'deleted': false,
            'syncVersion': 1,
            'businessDate': '2026-06-01',
            'takenAt': '2026-06-01T08:00:00Z',
            'status': 'ready',
            'hasResult': true,
            'imageDeleted': false
          },
          {
            'id': 'p-done',
            'deleted': false,
            'syncVersion': 1,
            'businessDate': '2026-06-01',
            'takenAt': '2026-06-01T08:00:00Z',
            'status': 'committed',
            'hasResult': true,
            'imageDeleted': false
          },
        ],
        'transactions': [
          localTx('of-ready', '2026-06-01', captureId: 'p-ready'),
          localTx('of-done', '2026-06-01', captureId: 'p-done'),
        ],
      });
      await pruner.prune();
      expect(await left(), ['of-ready']);
    });

    test('customers, their balances and the ledger are never touched',
        () async {
      await ChangesApplier(db).apply({
        'contacts': [
          {
            'id': 'c1',
            'deleted': false,
            'syncVersion': 1,
            'name': 'x',
            'phone': null,
            'notes': null,
            'balances': {'ILS': 500},
            'lastEntryAt': '2026-01-01T00:00:00Z'
          },
        ],
        'ledgers': [
          {
            'id': 'l1',
            'deleted': false,
            'syncVersion': 1,
            'type': 'debts',
            'showTime': false,
            'configured': true
          },
        ],
        'transactions': [localTx('old', '2026-01-01')],
      });
      await pruner.prune();
      expect((await db.select(db.contacts).getSingle()).balances, {'ILS': 500});
      expect(await db.select(db.ledgers).get(), hasLength(1));
      expect(await left(), isEmpty);
    });

    test('runs at most once a day', () async {
      await ChangesApplier(db).apply({
        'transactions': [localTx('old1', '2026-06-01')]
      });
      expect(await pruner.pruneIfDue(), 1);

      await ChangesApplier(db).apply({
        'transactions': [localTx('old2', '2026-06-01')]
      });
      clock = clock.add(const Duration(hours: 5));
      expect(await pruner.pruneIfDue(), 0); // too soon
      expect(await left(), ['old2']);

      clock = clock.add(const Duration(hours: 20));
      expect(await pruner.pruneIfDue(), 1);
    });

    test('a smaller window from the server prunes more', () async {
      await state.write(
          SyncStateStore.localWindowDaysKey, '30'); // first day 2026-09-03
      await ChangesApplier(db).apply({
        'transactions': [localTx('a', '2026-09-02'), localTx('b', '2026-09-03')]
      });
      await pruner.prune();
      expect(await left(), ['b']);
    });
  });
}
